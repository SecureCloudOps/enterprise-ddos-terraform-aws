from diagrams import Diagram, Cluster, Edge
from diagrams.aws.network import CloudFront, Route53, ELB, InternetGateway
from diagrams.aws.security import WAF, Shield, IAM, KMS
from diagrams.aws.compute import EKS, ECS, EC2
from diagrams.aws.management import Cloudwatch, Cloudtrail
from diagrams.aws.storage import S3
from diagrams.aws.analytics import Athena
from diagrams.aws.database import Dynamodb
from diagrams.aws.integration import SNS
from diagrams.aws.general import Users


# ====== Quick switches (pick your backend compute) ======
BACKEND_PLATFORM = "EKS"  # "EKS" or "ECS" or "EC2"
ENV_NAME = "prod"

graph_attr = {
    "fontsize": "18",
    "pad": "0.4",
    "splines": "spline",
    "nodesep": "0.6",
    "ranksep": "0.8",
}

node_attr = {
    "fontsize": "12",
}

edge_attr = {
    "fontsize": "11",
}


def backend_node():
    if BACKEND_PLATFORM.upper() == "EKS":
        return EKS("EKS cluster\n(private)")
    if BACKEND_PLATFORM.upper() == "ECS":
        return ECS("ECS service\n(private)")
    return EC2("EC2 ASG\n(private)")


with Diagram(
    f"Enterprise DDoS Protection on AWS ({ENV_NAME})",
    filename="ddos_protection_architecture",
    show=False,
    direction="LR",
    graph_attr=graph_attr,
    node_attr=node_attr,
    edge_attr=edge_attr,
):
    # External actors
    users = Users("Internet Users / Bots")

    # DNS
    with Cluster("Edge / DNS"):
        dns = Route53("Route 53\nDNS")
        igw = InternetGateway("Internet")

    # Edge protections
    with Cluster("Edge Protection"):
        cf = CloudFront("CloudFront\nCDN / Edge")
        waf = WAF("AWS WAF\nrate limit, managed rules")
        shield = Shield("AWS Shield Advanced\nDDoS mitigation")

    # Ingress to origin
    with Cluster("Origin Ingress"):
        alb = ELB("Application Load Balancer\n(public)")

    # VPC + private app tier
    with Cluster("VPC (private subnets)"):
        app = backend_node()
        cw = Cloudwatch("CloudWatch\nmetrics/alarms")
        sns = SNS("SNS\nalerts")

    # Logging + analysis
    with Cluster("Logging & Analysis"):
        s3_logs = S3("S3\nWAF/ALB/CloudFront logs")
        athena = Athena("Athena\nlog queries")
        kms = KMS("KMS\nS3 encryption")
        ct = Cloudtrail("CloudTrail\nAPI audit")
        ddb = Dynamodb("DynamoDB\nTerraform lock (optional)")

    with Cluster("Access Control"):
        iam = IAM("IAM\nleast privilege")

    # ====== Traffic flow ======
    users >> Edge(label="HTTPS") >> igw >> dns >> cf

    # Typical association: WAF attached to CloudFront; Shield Advanced enabled for CF/ALB
    cf >> Edge(label="WAF inspection") >> waf
    cf >> Edge(label="Shield Advanced") >> shield

    # WAF/Shield protect the path to ALB origin
    cf >> Edge(label="Origin request") >> alb

    # ALB to private backend
    alb >> Edge(label="Forward to targets") >> app

    # ====== Observability / alerts ======
    app >> Edge(label="metrics/logs") >> cw
    cw >> Edge(label="alarms") >> sns

    # ====== Centralized logging ======
    # CloudFront/WAF/ALB logs landing in S3
    cf >> Edge(style="dashed", label="access logs") >> s3_logs
    waf >> Edge(style="dashed", label="waf logs") >> s3_logs
    alb >> Edge(style="dashed", label="alb access logs") >> s3_logs

    # Encrypt logs with KMS
    s3_logs >> Edge(style="dashed", label="encrypt") >> kms

    # Query logs with Athena
    athena << Edge(label="query") << s3_logs

    # Audit trail
    ct >> Edge(style="dashed", label="audit events") >> s3_logs

    # IAM controls
    iam >> Edge(style="dashed", label="policies/roles") >> [cf, waf, shield, alb, app, s3_logs, athena, ct]

    # Optional note: DynamoDB lock for Terraform state (not required for diagram, but shown)
    ddb << Edge(style="dashed", label="state lock") << iam





