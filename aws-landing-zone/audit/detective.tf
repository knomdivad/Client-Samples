resource "aws_detective_organization_admin_account" "detective" {
  account_id = var.accounts.audit
}

resource "aws_detective_organization_configuration" "detective" {
  count      = var.services.detective.enabled ? 1 : 0
  provider   = aws.audit
  depends_on = [aws_detective_organization_admin_account.detective]

  auto_enable = true
  graph_arn   = aws_detective_graph.detective[0].graph_arn
}

resource "aws_detective_graph" "detective" {
  count      = var.services.detective.enabled ? 1 : 0
  provider   = aws.audit
  depends_on = [aws_detective_organization_admin_account.detective]


}
