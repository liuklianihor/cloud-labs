resource "random_string" "storage_suffix" {
  length  = 8
  upper   = false
  lower   = true
  numeric = true
  special = false
}

locals {
  storage_account_name = substr("stlab6${random_string.storage_suffix.result}", 0, 24)
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "vnet1" {
  name                = "az104-vnet1"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "default" {
  name                 = "subnet0"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = var.subnet_address_prefix
}

resource "azurerm_public_ip" "vm1" {
  name                = "az104-vm1-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1"]
}

resource "azurerm_public_ip" "vm2" {
  name                = "az104-vm2-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["2"]
}

resource "azurerm_network_interface" "vm1" {
  name                = "az104-vm1-nic"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.default.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm1.id
  }
}

resource "azurerm_network_interface" "vm2" {
  name                = "az104-vm2-nic"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.default.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm2.id
  }
}

resource "azurerm_virtual_machine" "vm1" {
  name                  = "az104-vm1"
  location              = azurerm_resource_group.lab.location
  resource_group_name   = azurerm_resource_group.lab.name
  network_interface_ids = [azurerm_network_interface.vm1.id]
  vm_size               = var.vm1_resized_size
  zones                 = ["1"]

  delete_os_disk_on_termination    = true
  delete_data_disks_on_termination  = true

  storage_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = "latest"
  }

  storage_os_disk {
    name              = "az104-vm1-osdisk"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Premium_LRS"
  }

  os_profile {
    computer_name  = "az104vm1"
    admin_username  = var.admin_username
    admin_password  = var.admin_password
  }

  os_profile_windows_config {
    provision_vm_agent = true
  }

  tags = {
    lab = "lab8"
    role = "standalone-vm"
  }
}

resource "azurerm_virtual_machine_data_disk_attachment" "vm1_disk" {
  managed_disk_id    = azurerm_managed_disk.vm1_data.id
  virtual_machine_id = azurerm_virtual_machine.vm1.id
  lun                = 0
  caching            = "ReadWrite"
}

resource "azurerm_managed_disk" "vm1_data" {
  name                 = "vm1-disk1"
  location             = azurerm_resource_group.lab.location
  resource_group_name  = azurerm_resource_group.lab.name
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = 128
  zone                 = "1"

  tags = {
    lab = "lab8"
    role = "data-disk"
  }
}

resource "azurerm_virtual_machine" "vm2" {
  name                  = "az104-vm2"
  location              = azurerm_resource_group.lab.location
  resource_group_name   = azurerm_resource_group.lab.name
  network_interface_ids = [azurerm_network_interface.vm2.id]
  vm_size               = var.vm_size
  zones                 = ["2"]

  delete_os_disk_on_termination    = true
  delete_data_disks_on_termination  = true

  storage_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = "latest"
  }

  storage_os_disk {
    name              = "az104-vm2-osdisk"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Premium_LRS"
  }

  os_profile {
    computer_name  = "az104vm2"
    admin_username  = var.admin_username
    admin_password  = var.admin_password
  }

  os_profile_windows_config {
    provision_vm_agent = true
  }

  tags = {
    lab = "lab8"
    role = "standalone-vm"
  }
}

resource "azurerm_public_ip" "vmss" {
  name                = "vmss-lb-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "vmss" {
  name                = "vmss-lb"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "vmss-lb-fe"
    public_ip_address_id = azurerm_public_ip.vmss.id
  }
}

resource "azurerm_lb_backend_address_pool" "vmss" {
  name            = "vmss-lb-bepool"
  loadbalancer_id = azurerm_lb.vmss.id
}

resource "azurerm_lb_probe" "vmss" {
  name            = "http-probe"
  loadbalancer_id = azurerm_lb.vmss.id
  protocol        = "Tcp"
  port            = 80
}

resource "azurerm_lb_rule" "vmss_http" {
  name                           = "http-rule"
  loadbalancer_id                = azurerm_lb.vmss.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "vmss-lb-fe"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.vmss.id]
  probe_id                       = azurerm_lb_probe.vmss.id
  enable_floating_ip             = false
  idle_timeout_in_minutes        = 4
  load_distribution              = "Default"
  disable_outbound_snat          = false
}

resource "azurerm_virtual_network" "vmss" {
  name                = "vmss-vnet"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.82.0.0/20"]
}

resource "azurerm_subnet" "vmss" {
  name                 = "subnet0"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.vmss.name
  address_prefixes     = ["10.82.0.0/24"]
}

resource "azurerm_network_security_group" "vmss" {
  name                = "vmss1-nsg"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  security_rule {
    name                       = "allow-http"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range         = "*"
    destination_port_range    = "80"
    source_address_prefix     = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "vmss" {
  subnet_id                 = azurerm_subnet.vmss.id
  network_security_group_id = azurerm_network_security_group.vmss.id
}

resource "azurerm_virtual_machine_scale_set" "vmss1" {
  name                = var.vmss_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  upgrade_policy_mode = "Automatic"
  zones               = var.vmss_zones
  overprovision       = false

  sku {
    name     = var.vmss_size
    tier     = "Standard"
    capacity = var.vmss_instance_count
  }

  storage_profile_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = "latest"
  }

  storage_profile_os_disk {
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }

  os_profile {
    computer_name_prefix = "vmss1"
    admin_username       = var.admin_username
    admin_password       = var.admin_password
  }

  os_profile_windows_config {
    provision_vm_agent = true
  }

  network_profile {
    name    = "vmss1-network-profile"
    primary = true

    ip_configuration {
      name                                   = "internal"
      primary                                = true
      subnet_id                              = azurerm_subnet.vmss.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.vmss.id]
    }
  }

  tags = {
    lab = "lab8"
    role = "vmss"
  }
}

resource "azurerm_monitor_autoscale_setting" "vmss1" {
  name                = "${var.vmss_name}-autoscale"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  target_resource_id  = azurerm_virtual_machine_scale_set.vmss1.id
  enabled             = true

  profile {
    name = "cpu-autoscale"

    capacity {
      default = 2
      minimum = 1
      maximum = 5
    }

    rule {
      metric_trigger {
        metric_name         = "Percentage CPU"
        metric_resource_id  = azurerm_virtual_machine_scale_set.vmss1.id
        time_grain          = "PT1M"
        statistic           = "Average"
        time_window         = "PT5M"
        time_aggregation    = "Average"
        operator            = "GreaterThan"
        threshold           = 75
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    rule {
      metric_trigger {
        metric_name         = "Percentage CPU"
        metric_resource_id  = azurerm_virtual_machine_scale_set.vmss1.id
        time_grain          = "PT1M"
        statistic           = "Average"
        time_window         = "PT5M"
        time_aggregation    = "Average"
        operator            = "LessThan"
        threshold           = 25
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }
}

output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "standalone_vm_1_name" {
  value = azurerm_virtual_machine.vm1.name
}

output "standalone_vm_2_name" {
  value = azurerm_virtual_machine.vm2.name
}

output "vm1_public_ip" {
  value = azurerm_public_ip.vm1.ip_address
}

output "vm2_public_ip" {
  value = azurerm_public_ip.vm2.ip_address
}

output "vmss_name" {
  value = azurerm_virtual_machine_scale_set.vmss1.name
}

output "vmss_public_ip" {
  value = azurerm_public_ip.vmss.ip_address
}

output "vm1_data_disk_name" {
  value = azurerm_managed_disk.vm1_data.name
}
