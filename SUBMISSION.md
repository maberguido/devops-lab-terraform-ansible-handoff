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
PASTE THE PLAY RECAP LINES HERE
```

`curl http://32.196.140.152/api/status`:

```
PASTE THE JSON OUTPUT HERE
```

I edited nothing by hand. Two design choices made that possible:

1. **Dynamic inventory by tags:** Ansible asks AWS for servers with my `student` and `lab` tags and groups them by their `Role` tag, so the new app server appears in `role_app` automatically.
2. **The IP is