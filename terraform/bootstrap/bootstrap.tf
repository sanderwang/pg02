data "aws_iam_policy_document" "tf-runner-trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::472882997329:role/kubenuts/pg02/*"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalTag/kubenuts/assumes"
      values   = ["tf-runner"]
    }
  }

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::472882997329:user/sander.wang@narvar.com"]
    }
  }
}

resource "aws_iam_role" "tf-runner" {
  name               = "pg02-kubenuts-tf"
  path               = "/kubenuts/pg02/"
  assume_role_policy = data.aws_iam_policy_document.tf-runner-trust.json
}

data "aws_iam_policy_document" "tf-runner-operations" {
  statement {
    sid    = "CostReporting"
    effect = "Allow"
    actions = [
      "athena:*",
      "cur:*",
      "glue:*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "EC2SpotFeed"
    effect = "Allow"
    actions = [
      "ec2:CreateSpotDatafeedSubscription",
      "ec2:DeleteSpotDatafeedSubscription",
      "ec2:DescribeSpotDatafeedSubscription",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "StackEKS"
    effect    = "Allow"
    actions   = ["eks:DescribeCluster"]
    resources = ["arn:aws:eks:us-west-2:472882997329:cluster/eks-playground"]
  }

  statement {
    sid       = "ELBRead"
    effect    = "Allow"
    actions   = ["elasticloadbalancing:Describe*"]
    resources = ["*"]
  }

  statement {
    sid       = "StackIAM"
    effect    = "Allow"
    actions   = ["iam:*"]
    resources = ["arn:aws:iam::472882997329:role/kubenuts/pg02/*"]
  }

  statement {
    sid       = "OIDCProviderRead"
    effect    = "Allow"
    actions   = ["iam:GetOpenIDConnectProvider"]
    resources = ["arn:aws:iam::472882997329:oidc-provider/oidc.eks.us-west-2.amazonaws.com/id/*"]
  }

  statement {
    sid       = "OIDCProviderList"
    effect    = "Allow"
    actions   = ["iam:ListOpenIDConnectProviders"]
    resources = ["*"]
  }

  statement {
    sid    = "Route53Read"
    effect = "Allow"
    actions = [
      "route53:GetHostedZone",
      "route53:ListHostedZones",
      "route53:ListHostedZonesByName",
      "route53:ListTagsForResource",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "S3"
    effect    = "Allow"
    actions   = ["s3:*"]
    resources = ["*"]
  }

  statement {
    sid       = "StackSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:*"]
    resources = ["arn:aws:secretsmanager:us-west-2:472882997329:secret:pg02/*"]
  }

  statement {
    sid     = "StackWAFv2"
    effect  = "Allow"
    actions = ["wafv2:*"]
    resources = [
      "arn:aws:elasticloadbalancing:us-west-2:472882997329:loadbalancer/app/*",
      "arn:aws:wafv2:us-west-2:472882997329:regional/ipset/pg02-*",
      "arn:aws:wafv2:us-west-2:472882997329:regional/webacl/pg02-*",
    ]
  }

  statement {
    sid       = "WAFv2ResourceRead"
    effect    = "Allow"
    actions   = ["wafv2:GetWebACLForResource"]
    resources = ["arn:aws:wafv2:us-west-2:472882997329:regional/webacl/*/*"]
  }

  statement {
    sid       = "WAFv2List"
    effect    = "Allow"
    actions   = ["wafv2:List*"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "tf-runner-operations" {
  name   = "tf-runner-operations"
  role   = aws_iam_role.tf-runner.id
  policy = data.aws_iam_policy_document.tf-runner-operations.json
}

output "tf_runner_role_arn" {
  value = aws_iam_role.tf-runner.arn
}
