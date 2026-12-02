variable "report_port" {
  type    = number
  default = 8800

  validation {
    condition     = var.report_port >= 1 && var.report_port <= 65535 && floor(var.report_port) == var.report_port
    error_message = "report_port must be a whole number between 1 and 65535."
  }
}

variable "student_id_last4" {
  type = string

  validation {
    condition     = can(regex("^[0-9]{4}$", var.student_id_last4))
    error_message = "student_id_last4 must be exactly four digits."
  }
}
