# Submission

Fork URL: <!-- paste the URL of your fork here -->

## Files to commit

- [ ] `terraform/servers.tf`: key pair, security groups, the two servers and the outputs (the network in `main.tf` is provided)
- [ ] `inventory.aws_ec2.yml`: the dynamic inventory
- [ ] `site.yml` (plays 2 and 3) and `templates/pollie.conf.j2`

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. The Nginx template needs the private IP of the app server. Paste the line and say where that value comes from (Terraform, AWS, Ansible?) and what happens to it when the app server is rebuilt.

**Your answer:**

<!-- replace this line with your answer -->

### Q2. Replace the app server (`terraform apply -replace=...`), run the playbook again and `curl` the web server's `/api/status`. Paste both. What did you have to edit by hand? If the answer is "nothing", which two design choices made that true?

**Your answer:**

<!-- replace this line with your answer -->

### Q3. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

<!-- replace this line with your answer -->

### Q4. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

<!-- replace this line with your answer -->
