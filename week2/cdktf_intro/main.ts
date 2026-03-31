import { Construct } from "constructs";
import { App, TerraformOutput, TerraformStack } from "cdktf";
import { AwsProvider  } from "@cdktf/provider-aws/lib/provider";
import {
  instance,
  securityGroup,
  dataAwsVpc,
  dataAwsSubnets,
  dataAwsSubnet,
} from "@cdktf/provider-aws";
import { Fn } from "cdktf";


class MyStack extends TerraformStack {
  constructor(scope: Construct, id: string) {
    super(scope, id);

    new AwsProvider(this, "aws", {
      region: "us-east-1"
    });

    const vpc = new dataAwsVpc.DataAwsVpc(this, "vpc", {
      filter: [
        {
          name: "tag:Name",
          values: ["Cloud360VPC"]
        }
      ]
    });

    const subnets = new dataAwsSubnets.DataAwsSubnets(this, "subnets", {
      filter: [
        {
          name: "vpc-id",
          values: [vpc.id]
        }
      ]
    });

    const subnet = new dataAwsSubnet.DataAwsSubnet(this, "subnet", {
      id: Fn.element(subnets.ids, 0),
    });

    const pingableSG = new securityGroup.SecurityGroup(this, "pingable_sg", {
      name: "my-ping-group",
      description: "Allow ICMP ping",
      vpcId: vpc.id,
      ingress: [{
        fromPort: -1,
        toPort: -1,
        protocol: "icmp",
        cidrBlocks: ["0.0.0.0/0"]
      }],
      egress: [
        {
          fromPort: 0,
          toPort: 0,
          protocol: "-1",
          cidrBlocks: ["0.0.0.0/0"]
        }
      ],
    })

    for (var i = 0; i < 10; i++){
      const vm1 = new instance.Instance(this, `my_pingable_${i}`, {
        ami: "ami-0c02fb55956c7d316",
        instanceType: "t2.micro",
        subnetId: subnet.id,
        vpcSecurityGroupIds: [pingableSG.id],
        associatePublicIpAddress: true,
        tags: {
          Name: `pingable-instance-from-cdktf-${i}`
        }
      })
  
      new TerraformOutput(this, `pingable_ip_${i}`, {
        value: vm1.publicIp
      })
    }

    

    // for (var i = 0; i < 2; i++) {
      
    // }

  }
}

const app = new App();
new MyStack(app, "cdktf_intro");
app.synth();
