terraform {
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

resource "aws_instance" "web" {
  ami           = "ami-0c55b159cbfafe1f0"
  # manual: t2.micro. LocalStack 4.12 bug: for burstable T types the provider reads
  # DescribeInstanceCreditSpecifications, LocalStack answers nextToken="string" and the
  # provider pages forever (apply never ends). A non-burstable type avoids that call.
  # No costs: this instance exists only inside LocalStack.
  instance_type = "m5.large"

  tags = {
    Name = "lab-instance"
  }
}

output "public_ip" {
  value = aws_instance.web.public_ip
}
