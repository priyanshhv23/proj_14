provider "aws" {

  region = "eu-west-1"

}



module "eks" {

  source  = "terraform-aws-modules/eks/aws"

  version = "~> 20.0"



  cluster_name    = "my-eks-cluster"

  cluster_version = "1.30"



  # --- YOUR NETWORK (eu-west-1) ---

  vpc_id     = "vpc-0bb7de70641474c0a"

  subnet_ids = ["subnet-078167f270f75f81e", "subnet-0e6cb4132897a3dd1"]



  # --- SECURITY GROUP BYPASS ---

  # Don't create new ones, use the default one

  create_cluster_security_group = false

  create_node_security_group    = false

  cluster_security_group_id     = "sg-0211ddebd0a3b8935"



  # --- ACCESS ---

  cluster_endpoint_public_access = true

  enable_cluster_creator_admin_permissions = true



  # --- DISABLE KMS ---

  create_kms_key = false

  cluster_encryption_config = {}



  # --- NODES (The Fix) ---

  eks_managed_node_groups = {

    default = {

      instance_types = ["t3.medium"]

      min_size       = 1

      max_size       = 2

      desired_size   = 1



      # 1. Use Existing Security Group

      create_security_group  = false

      vpc_security_group_ids = ["sg-0211ddebd0a3b8935"]



      # 2. Use Existing IAM Role (The "EKSNode" role you found)

      create_iam_role = false

      iam_role_arn    = "arn:aws:iam::590507089733:role/EKSNode"

      

      # 3. Disable Launch Templates (Crucial for your permission error)

      create_launch_template = false

      use_custom_launch_template = false

    }

  }

}
