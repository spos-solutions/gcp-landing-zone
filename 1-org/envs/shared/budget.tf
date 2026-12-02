/******************************************
  Primary billing account spend cap
  Alerts only (a budget cannot stop spend).
*****************************************/

resource "google_billing_budget" "landing_zone_cap" {
  billing_account = local.billing_account
  display_name    = "landing-zone-cap"

  amount {
    specified_amount {
      currency_code = "USD"
      units         = "25"
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }
  threshold_rules {
    threshold_percent = 0.9
  }
  threshold_rules {
    threshold_percent = 1.0
  }
  threshold_rules {
    threshold_percent = 1.0
    spend_basis       = "FORECASTED_SPEND"
  }

  all_updates_rule {
    monitoring_notification_channels = []
    disable_default_iam_recipients   = false
  }
}
