import subprocess

address = 'module.eks.module.eks_managed_node_group["apple_nodes"].aws_eks_node_group.this[0]'
subprocess.run(["terraform", "state", "show", address], check=False)
