## Timeout Error when remote-executing scripts on host
### Problem:
This error occurs prominently in exercise 29 where a bash scipt is remotely executed on one host to check if the `apt-chacher-ng` service on the other host is already available. Since the script can be running for more then a minute a timeout error is thrown by terraform.

Sometimes the setup of `apt-cacher-ng` is fast enough and the terraform setup runs uninterupted and without errors.

### Workaround:
Simply executing `terraform apply` again after the error is thrown reruns the setup from the step where the error was thrown. This creates the missing resources successfully.
