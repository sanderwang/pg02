terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    assume_role = {
      role_arn = "arn:aws:iam::472882997329:role/kubenuts/pg02/pg02-kubenuts-tf"
    }
    region       = "us-west-2"
    bucket       = "tf-playground-ny2mimvtuwdotjwg9ne4yg"
    key          = "kubenutty/opencost/terraform.tfstate"
    use_lockfile = true
  }
}

provider "aws" {
  assume_role {
    role_arn = "arn:aws:iam::472882997329:role/kubenuts/pg02/pg02-kubenuts-tf"
  }
  default_tags {
    tags = {
      ManagedBy = "kubenuts"
    }
  }
  allowed_account_ids = ["472882997329"]
  region              = "us-west-2"
}

provider "aws" {
  assume_role {
    role_arn = "arn:aws:iam::472882997329:role/kubenuts/pg02/pg02-kubenuts-tf"
  }
  default_tags {
    tags = {
      ManagedBy = "kubenuts"
    }
  }
  alias               = "billing"
  allowed_account_ids = ["472882997329"]
  region              = "us-east-1"
}
