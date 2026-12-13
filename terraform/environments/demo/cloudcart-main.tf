# -------------------------------------------------------------------
# IAM role variables (use lab-provided roles when iam:PassRole / IAM create is restricted)
# -------------------------------------------------------------------

variable "create_iam_roles" {
  description = "Set to true only if your IAM user has permissions to create IAM roles and attach policies."
  type        = bool
  default     = false
}

variable "eks_cluster_role_arn" {
  description = "ARN of an existing IAM role for the EKS control plane (used when create_iam_roles = false)."
  type        = string
  default     = ""
}

variable "eks_node_role_arn" {
  description = "ARN of an existing IAM role for the EKS managed node group (used when create_iam_roles = false)."
  type        = string
  default     = ""
}

locals {
  cluster_role_arn = var.create_iam_roles ? aws_iam_role.eks_cluster[0].arn : var.eks_cluster_role_arn
  node_role_arn    = var.create_iam_roles ? aws_iam_role.eks_nodes[0].arn : var.eks_node_role_arn
}

# -------------------------------------------------------------------
# IAM role for EKS control plane (optional)
# -------------------------------------------------------------------

resource "aws_iam_role" "eks_cluster" {
  count = var.create_iam_roles ? 1 : 0
  name  = "${var.project_name}-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.eks_cluster[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# -------------------------------------------------------------------
# IAM role for EKS worker nodes (optional)
# -------------------------------------------------------------------

resource "aws_iam_role" "eks_nodes" {
  count = var.create_iam_roles ? 1 : 0
  name  = "${var.project_name}-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "eks_worker_node" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.eks_nodes[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.eks_nodes[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_ecr_readonly" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.eks_nodes[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}
