include {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
  #mock_outputs = {
  # vpc_id             = "vpc-xxxx"
   # compute_subnet_ids = ["subnet-aaa", "subnet-bbb"]
   # data_subnet_ids    = ["subnet-ccc", "subnet-ddd"]
   # tags = {
     # Environment = "dev"
     # Project     = "ABC"
     # Owner       = "WorkloadTeam"
    #}
  #}
}


terraform {
  source = "../../../modules/tgw-attach"
}

inputs = {
  region           = "us-west-2"
  environment      = "dev"  #customer to modify
  account_name     = "dev-account" #customer to modify
  application_name = "ABC" #customer to modify
  cost_center      = "1234" #customer to modify
  business_unit    = "DataPlatform" #customer to modify
  datalake_role_arn = "arn:aws:iam::111111111111:role/AWSControlTowerExecution" #role is required for TGW attach module

   # VPC ID from the vpc module outputs
  vpc_id = dependency.vpc.outputs.vpc_id

  # Attach both compute and data subnets (multi-AZ)
  subnet_ids = concat(
    dependency.vpc.outputs.compute_subnet_ids # use either compute or data subnets(each have two subnets in different AZs)
    #dependency.vpc.outputs.data_subnet_ids
  )


# Pass remote state backend info from your root TGW module
  remote_state_bucket = "terraform-state202506.8258"
  remote_state_key    = "terraform.tfstate"
  remote_state_region = "us-west-2"

  # Route table association and propagation
  associate_to_tgw_route_table = true
  propagate_to_tgw_route_table = true

  # Pass through consistent tags
   base_tags = dependency.vpc.outputs.tags

  additional_tags = {
    ManagedBy = "Terraform"
  }
}
