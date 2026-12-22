# base_sdk: what belongs here

Ray, 2026-12-21: "Not everything needs to go to base only what can benefit
all... if we putting everything in base we are letting everyone carry all bags
even if they need two."

- A feature goes in base only when every app benefits from it (sign-in
  renewal, the connection dot, the update notice, rating the app).
- Anything else goes to the SDK whose job it is: messages, chat and
  notifications in comms_sdk, the business's books in erp_sdk, sign-in steps in
  auth_sdk. What only one app draws stays in that app.
- Picture files and plugins weigh the most: every app that composes base
  carries them, used or not.
