import subprocess

items = [
    ('module.eks.aws_eks_addon.this["vpc-cni"]', 'apple-website-eks:vpc-cni'),
    ('module.eks.aws_eks_addon.this["kube-proxy"]', 'apple-website-eks:kube-proxy'),
    ('module.eks.aws_eks_addon.this["coredns"]', 'apple-website-eks:coredns')
]

for address, addon_id in items:
    result = subprocess.run(["terraform", "import", address, addon_id])
    if result.returncode != 0:
        raise SystemExit(f"Import failed: {addon_id}")

print("All three EKS add-ons imported successfully.")
