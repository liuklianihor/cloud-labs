resource "msgraph_resource" "az104_user1" {
  url = "users"

  body = {
    accountEnabled    = true
    displayName       = "az104-user1"
    mailNickname      = "az104-user1"
    userPrincipalName = "az104-user1@${var.tenant_domain}"
    jobTitle          = "IT Lab Administrator"
    department        = "IT"
    usageLocation     = "US"
    passwordProfile = {
      forceChangePasswordNextSignIn = true
      password                      = "ChangeMe!123456789"
    }
  } 
}

resource "msgraph_resource" "guest_user" {
  url = "users"

  body = {
    accountEnabled    = true
    displayName       = var.guest_display_name
    mailNickname      = replace(lower(var.guest_email), "@", ".")
    userPrincipalName = "${replace(lower(split("@", var.guest_email)[0]), " ", "")}@${var.tenant_domain}"
    jobTitle          = "IT Lab Administrator"
    department        = "IT"
    usageLocation     = "US"
    passwordProfile = {
      forceChangePasswordNextSignIn = true
      password                      = "ChangeMe!123456789"
    }
  }
}

resource "msgraph_resource" "it_lab_admins" {
  url = "groups"

  body = {
    displayName     = "IT Lab Administrators"
    description     = "Administrators that manage the IT lab"
    mailEnabled     = false
    mailNickname    = "it-lab-administrators"
    securityEnabled = true
  }
}

resource "msgraph_resource" "it_lab_admins_member_user1" {
  url = "groups/${msgraph_resource.it_lab_admins.id}/members/$ref"

  body = {
    "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/${msgraph_resource.az104_user1.id}"
  }

  depends_on = [
    msgraph_resource.az104_user1,
    msgraph_resource.it_lab_admins
  ]
}

resource "msgraph_resource" "it_lab_admins_member_guest" {
  url = "groups/${msgraph_resource.it_lab_admins.id}/members/$ref"

  body = {
    "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/${msgraph_resource.guest_user.id}"
  }

  depends_on = [
    msgraph_resource.guest_user,
    msgraph_resource.it_lab_admins
  ]
}
