# Feedback

Every app gives its users a way to send feedback from inside the app.

## Rules for agents
- Put a "Send Feedback…" item in the same menu as the About item (`about.md`).
- Default channel: one Google Form shared by every app, behind each app's own UI. A native form posts to the form's `formResponse` URL; never show the Google page or open it in a browser. Collecting a message is not the product, so build no table, route or model for it. The form's URL and `entry.<id>`s are environment facts, recorded outside this constitution.
- Ask for a message and an optional email, nothing else. Send the app's name, version and build with it (`about.md`) so a report traces to an app and a commit. The app field is short answer, never a dropdown: a dropdown drops any value it does not list, so a new app's feedback would vanish. Anything more personal needs a note next to the form saying it goes to Google (`../principles/least-privilege.md`).
- If sending fails, say so and keep what the user typed.
- Prove it with one real submission and check every field arrived in the linked Sheet: a `no-cors` POST reports success even when an `entry.<id>` is wrong.
- A public repo may also link to its GitHub issues, pre-filled with the version and build, for users who have an account.

## Deviate when
Feedback for one app must be readable by people who must not see the others: give that app its own form. The input drives the product or needs a reply inside the app, such as support tickets: model it properly. It must stay out of Google for legal reasons: use the product's own backend. A CLI or library has no menu: point to GitHub issues from `--help` and the README.

## Smells
No way to reach the developer from the app, a feedback item that opens Google in a browser, answers silently dropped by a wrong `entry.<id>`, a form per app for no reason, an app dropdown, an email or account id sent with no note saying where it goes.
