terraform {
  backend "s3" {
    bucket         = "my-terraform-state-0d986197" # bucket from backend-setup (output s3_bucket_name)
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true

    # LocalStack: S3 and DynamoDB of the emulator on this PC
    access_key                  = "test"
    secret_key                  = "test"
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    use_path_style              = true

    endpoints = {
      s3       = "http://localhost:4566"
      dynamodb = "http://localhost:4566"
      sts      = "http://localhost:4566"
    }
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  # LocalStack: AWS emulator in Docker on this PC (no real AWS account, no costs)
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    ec2 = "http://localhost:4566"
    sts = "http://localhost:4566"
  }
}

locals {
  environment = terraform.workspace

  # manual: t3.micro / t3.small / t3.medium; non-burstable m5 types because of the
  # LocalStack bug with T types (see part 2). "default" keeps the instance created above.
  instance_types = {
    default = "m5.large"
    dev     = "m5.large"
    staging = "m5.xlarge"
    prod    = "m5.2xlarge"
  }
}

resource "aws_instance" "example" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = local.instance_types[local.environment]

  tags = {
    Environment = local.environment
  }
}
