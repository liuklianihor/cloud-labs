resource "azurerm_resource_group" "core_rg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "vnet_main" {
  name                = "az104-06-vnet1"
  address_space       = ["10.60.0.0/22"]
  location            = azurerm_resource_group.core_rg.location
  resource_group_name = azurerm_resource_group.core_rg.name
}

resource "azurerm_subnet" "sub_a" {
  name                 = "az104-06-snet-0"
  resource_group_name  = azurerm_resource_group.core_rg.name
  virtual_network_name = azurerm_virtual_network.vnet_main.name
  address_prefixes     = ["10.60.0.0/24"]
}

resource "azurerm_subnet" "sub_b" {
  name                 = "az104-06-snet-1"
  resource_group_name  = azurerm_resource_group.core_rg.name
  virtual_network_name = azurerm_virtual_network.vnet_main.name
  address_prefixes     = ["10.60.1.0/24"]
}

resource "azurerm_subnet" "sub_c" {
  name                 = "az104-06-snet-2"
  resource_group_name  = azurerm_resource_group.core_rg.name
  virtual_network_name = azurerm_virtual_network.vnet_main.name
  address_prefixes     = ["10.60.2.0/24"]
}

resource "azurerm_subnet" "sub_gw" {
  name                 = "subnet-appgw"
  resource_group_name  = azurerm_resource_group.core_rg.name
  virtual_network_name = azurerm_virtual_network.vnet_main.name
  address_prefixes     = ["10.60.3.224/27"]
}

resource "azurerm_network_security_group" "nsg_base" {
  name                = "az104-06-nsg"
  location            = azurerm_resource_group.core_rg.location
  resource_group_name = azurerm_resource_group.core_rg.name

  security_rule {
    name                       = "allow-http-in"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix  = "*"
  }

  security_rule {
    name                       = "allow-http-from-lb"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix  = "*"
  }

  security_rule {
    name                       = "allow-http-from-vnet"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix  = "*"
  }

  security_rule {
    name                       = "deny-all-inbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix  = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "link_a" {
  subnet_id                 = azurerm_subnet.sub_a.id
  network_security_group_id = azurerm_network_security_group.nsg_base.id
}

resource "azurerm_subnet_network_security_group_association" "link_b" {
  subnet_id                 = azurerm_subnet.sub_b.id
  network_security_group_id = azurerm_network_security_group.nsg_base.id
}

resource "azurerm_subnet_network_security_group_association" "link_c" {
  subnet_id                 = azurerm_subnet.sub_c.id
  network_security_group_id = azurerm_network_security_group.nsg_base.id
}

resource "azurerm_network_interface" "vm_nic" {
  count               = 3
  name                = "az104-06-nic${count.index}"
  location            = azurerm_resource_group.core_rg.location
  resource_group_name = azurerm_resource_group.core_rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = count.index == 0 ? azurerm_subnet.sub_a.id : count.index == 1 ? azurerm_subnet.sub_b.id : azurerm_subnet.sub_c.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_windows_virtual_machine" "vm_inst" {
  count               = 3
  name                = "az104-06-vm${count.index}"
  resource_group_name = azurerm_resource_group.core_rg.name
  location            = azurerm_resource_group.core_rg.location
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password

  network_interface_ids = [azurerm_network_interface.vm_nic[count.index].id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }
}

resource "azurerm_virtual_machine_extension" "scripts" {
  count                = 3
  name                 = "az104-06-vm${count.index}-iis"
  virtual_machine_id   = azurerm_windows_virtual_machine.vm_inst[count.index].id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.9"

  settings = jsonencode({
    commandToExecute = (
      count.index == 0 ? "powershell.exe -ExecutionPolicy Bypass -Command \"Install-WindowsFeature Web-Server -IncludeManagementTools | Out-Null; New-Item -Path 'C:\\inetpub\\wwwroot' -ItemType Directory -Force | Out-Null; Set-Content -Path 'C:\\inetpub\\wwwroot\\iisstart.htm' -Value ('Hello from ' + $env:COMPUTERNAME) -Encoding Ascii\"" :
      count.index == 1 ? "powershell.exe -ExecutionPolicy Bypass -Command \"Install-WindowsFeature Web-Server -IncludeManagementTools | Out-Null; New-Item -Path 'C:\\inetpub\\wwwroot' -ItemType Directory -Force | Out-Null; New-Item -Path 'C:\\inetpub\\wwwroot\\image' -ItemType Directory -Force | Out-Null; Set-Content -Path 'C:\\inetpub\\wwwroot\\iisstart.htm' -Value ('Hello from ' + $env:COMPUTERNAME) -Encoding Ascii; Set-Content -Path 'C:\\inetpub\\wwwroot\\image\\iisstart.htm' -Value ('Img: ' + $env:COMPUTERNAME) -Encoding Ascii\"" :
      "powershell.exe -ExecutionPolicy Bypass -Command \"Install-WindowsFeature Web-Server -IncludeManagementTools | Out-Null; New-Item -Path 'C:\\inetpub\\wwwroot' -ItemType Directory -Force | Out-Null; New-Item -Path 'C:\\inetpub\\wwwroot\\video' -ItemType Directory -Force | Out-Null; Set-Content -Path 'C:\\inetpub\\wwwroot\\iisstart.htm' -Value ('Hello from ' + $env:COMPUTERNAME) -Encoding Ascii; Set-Content -Path 'C:\\inetpub\\wwwroot\\video\\iisstart.htm' -Value ('Vid: ' + $env:COMPUTERNAME) -Encoding Ascii\""
    )
  })
}

resource "azurerm_public_ip" "pip_lb" {
  name                = "az104-lbpip"
  location            = azurerm_resource_group.core_rg.location
  resource_group_name = azurerm_resource_group.core_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "lb_ext" {
  name                = "az104-lb"
  location            = azurerm_resource_group.core_rg.location
  resource_group_name = azurerm_resource_group.core_rg.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "az104-fe"
    public_ip_address_id = azurerm_public_ip.pip_lb.id
  }
}

resource "azurerm_lb_backend_address_pool" "pool_be" {
  loadbalancer_id = azurerm_lb.lb_ext.id
  name            = "az104-be"
}

resource "azurerm_network_interface_backend_address_pool_association" "bind_lb" {
  count                   = 2
  network_interface_id    = azurerm_network_interface.vm_nic[count.index].id
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = azurerm_lb_backend_address_pool.pool_be.id
}

resource "azurerm_lb_probe" "probe_hp" {
  loadbalancer_id     = azurerm_lb.lb_ext.id
  name                = "az104-hp"
  port                = 80
  protocol            = "Tcp"
  interval_in_seconds = 5
}

resource "azurerm_lb_rule" "rule_http" {
  loadbalancer_id                = azurerm_lb.lb_ext.id
  name                           = "az104-lbrule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "az104-fe"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.pool_be.id]
  probe_id                       = azurerm_lb_probe.probe_hp.id
  idle_timeout_in_minutes        = 4
  enable_floating_ip             = false
  tcp_reset_enabled              = false
  disable_outbound_snat          = false
}

resource "azurerm_public_ip" "pip_gw" {
  name                = "az104-gwpip"
  location            = azurerm_resource_group.core_rg.location
  resource_group_name = azurerm_resource_group.core_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_application_gateway" "agw_main" {
  name                = "az104-appgw"
  resource_group_name = azurerm_resource_group.core_rg.name
  location            = azurerm_resource_group.core_rg.location

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 2
  }

  gateway_ip_configuration {
    name      = "az104-appgw-ipcfg"
    subnet_id = azurerm_subnet.sub_gw.id
  }

  frontend_port {
    name = "port-80"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "az104-gwfe"
    public_ip_address_id = azurerm_public_ip.pip_gw.id
  }

  backend_address_pool {
    name         = "az104-appgwbe"
    ip_addresses = [for nic in azurerm_network_interface.vm_nic : nic.private_ip_address]
  }

  backend_address_pool {
    name         = "az104-imagebe"
    ip_addresses = [azurerm_network_interface.vm_nic[1].private_ip_address]
  }

  backend_address_pool {
    name         = "az104-videobe"
    ip_addresses = [azurerm_network_interface.vm_nic[2].private_ip_address]
  }

  backend_http_settings {
    name                  = "az104-http"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 60
  }

  http_listener {
    name                           = "az104-listener"
    frontend_ip_configuration_name = "az104-gwfe"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name               = "az104-gwrule"
    rule_type          = "PathBasedRouting"
    http_listener_name  = "az104-listener"
    url_path_map_name   = "az104-pathmap"
    priority           = 10
  }

  url_path_map {
    name                               = "az104-pathmap"
    default_backend_address_pool_name  = "az104-appgwbe"
    default_backend_http_settings_name = "az104-http"

    path_rule {
      name                      = "images"
      paths                     = ["/image/*"]
      backend_address_pool_name  = "az104-imagebe"
      backend_http_settings_name = "az104-http"
    }

    path_rule {
      name                      = "videos"
      paths                     = ["/video/*"]
      backend_address_pool_name  = "az104-videobe"
      backend_http_settings_name = "az104-http"
    }
  }
}