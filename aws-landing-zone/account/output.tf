output "account_id" {
  value = { for x in aws_servicecatalog_provisioned_product.account.outputs : x.key => x.value }["AccountId"]
}
