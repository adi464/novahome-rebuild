# Day 2 – Build log

## What I did
- Opened the novahome-rebuild project in VS Code.
- Replaced manifest/package.xml with a short list of what to download:
  all Apex classes, the 2 NovaHome permission sets, and 5 standard objects
  (Account, Contact, Case, Order, Product2). API version 68.0.
- Ran a retrieve to download that metadata from my Developer org.
- Result: 1 Apex class, 5 objects with their fields, list views and buttons,
  and 2 permission sets (185 files).

## Commands I used
- sf project retrieve start --manifest manifest\package.xml --target-org novahome-official
  (downloads everything on the package.xml list from my org)
- git status   (shows what changed)
- git add .    (stages all changes)
- git commit -m "..."  (saves a snapshot with a message)
- git push     (sends the snapshot to GitHub)

## Problems I faced and how I fixed them
- VS Code opened an old project folder. Fixed with File > Open Folder > novahome-rebuild.
- The first retrieve used PermissionSet = * and brought 11 permission sets,
  9 of them Salesforce internal ones (sfdcInternalInt__..., sfdc_aiplanner..., NextGen_...).
  Fixed by listing only NovaHome_Agent_Access and NovaHome_Integration_Access,
  deleting the permissionsets folder, and retrieving again.
- I edited the wrong line, so ApexClass disappeared from package.xml.
  Fixed by replacing the whole file with the correct version.
- I stopped a retrieve with Ctrl+C. Error "EEXIT: 130" just means it was stopped by me.
- "git add" without the dot added nothing. Fixed with "git add ."

## What I learned
- Retrieving an object also brings its fields, list views and buttons.
- A short, named package.xml keeps the repo clean and easy to explain;
  "*" can pull in Salesforce's own internal items.
- Check the files (and git status) before committing.

---
Prepared with help from a tutor; all steps performed by me.