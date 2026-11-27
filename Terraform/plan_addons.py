import subprocess

args = [
    "terraform",
    "plan",
    '-target=module.eks.aws_eks_addon.this["vpc-cni"]',
    '-target=module.eks.aws_eks_addon.this["kube-proxy"]',
    '-target=module.eks.aws_eks_addon.this["coredns"]'
]

subprocess.run(args, check=False)
