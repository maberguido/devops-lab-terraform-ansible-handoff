# Submission

Fork URL: https://github.com/maberguido/devops-lab-terraform-ansible-handoff

## Files to commit

- [x] `terraform/servers.tf`: key pair, security groups, the two servers and the outputs (the network in `main.tf` is provided)
- [x] `inventory.aws_ec2.yml`: the dynamic inventory
- [x] `site.yml` (plays 2 and 3) and `templates/pollie.conf.j2`

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. The Nginx template needs the private IP of the app server. Paste the line and say where that value comes from (Terraform, AWS, Ansible?) and what happens to it when the app server is rebuilt.

**Your answer:**

```
proxy_pass http://10.40.1.212:8000/;
```

The value comes from AWS through Ansible's dynamic inventory. AWS reports the app server's `private_ip_address`, and the template reads it with `hostvars[groups['role_app'][0]]['private_ip_address']`. No IP is typed in any file. When the app server is rebuilt, it gets a new private IP. The next `ansible-playbook` run re-renders the template with the new value, and the handler reloads nginx.

### Q2. Replace the app server (`terraform apply -replace=...`), run the playbook again and `curl` the web server's `/api/status`. Paste both. What did you have to edit by hand? If the answer is "nothing", which two design choices made that true?

**Your answer:**

PLAY RECAP after the replacement:

```
pollie-app                 : ok=11   changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
pollie-web                 : ok=12   changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

This recap is from a re-run after the replacement: changed=0 shows the playbook is idempotent. The first run after the replacement reconfigured the new pollie-app and updated the Nginx config on pollie-web.

`curl http://32.196.140.152/api/status`:

```
{
  "server": "pollie-app",
  "role": "app",
  "private_ip": "10.40.1.212",
  "managed_by": "ansible"
}
```

I edited nothing by hand. Two design choices made that possible:

1. **Dynamic inventory by tags:** Ansible asks AWS for servers with my `student` and `lab` tags and groups them by their `Role` tag, so the new app server appears in `role_app` automatically.
2. **The IP is read, never typed:** the nginx template gets the app's private IP from `hostvars`, so it updates itself on every run. The app's firewall also allows port 8000 from the web security group, not from an IP, so it still works for the new server.

### Q3. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

```
(first 25 checks omitted, all PASS)
PASS  GET http://<web>/ serves Pollie's web site
PASS  the response carries X-Served-By: pollie-web
PASS  GET /api/status goes through Nginx to the app server and returns JSON
PASS  the JSON carries the app server's real private IP (it came from the inventory, not from a typed value)
PASS  the app server's port 8000 is NOT reachable from the internet
PASS  the status service is enabled at boot

ALL CHECKS PASSED (31/31)
```

### Q4. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

```
Checking account 686699774218, region us-east-1
Your handle: guidomartini
PASS  no running EC2 instance tagged lab=terraform-ansible-handoff and student=guidomartini
PASS  no VPC tagged lab=terraform-ansible-handoff and student=guidomartini
PASS  no internet gateway tagged lab=terraform-ansible-handoff and student=guidomartini
PASS  no security group tagged lab=terraform-ansible-handoff and student=guidomartini
PASS  no key pair tagged lab=terraform-ansible-handoff and student=guidomartini
PASS  no Elastic IP tagged lab=terraform-ansible-handoff and student=guidomartini
PASS  the lab SSH key and the cloned Pollie source are gone from this folder

TEARDOWN VERIFIED (7/7) in account 686699774218
```