---
layout: page
lang: en
title: Privacy Policy
permalink: /en/privacy/
alternate: /confidentialite/
---
{% include legal/fields.html %}

# Privacy Policy

<p class="lastUpdated">Last updated: {{ updated }}</p>

Matumizi is an expense tracking and budgeting app published by {{ name }}, based in the Democratic Republic of the Congo, "we" below. This page explains which data the app uses, why, where it is kept and how to delete it.

In short: your data is only used to make the app work. We do not sell it, we show no ads and we do not track you across other apps.

## 1. The data we use

### Your account
- **Email address and password**, if you create an account with your email. The password is handled by Firebase Authentication: we never see it in plain text.
- **Name, email address and Google identifier**, if you sign in with Google.
- **The name you choose** to show in the app.

### Your financial data
Everything you enter in the app: accounts and balances, categories, transactions (amount, date, note), transfers, budgets, savings goals, debts and repayments, reminders, recurring expenses and settings.

This data is kept on your phone, encrypted, and **synced with your account** so you can find it again on another phone.

### Receipt photos
Photos you attach to a transaction are made smaller (1600 pixels at most), then **stored with your account** so you can find them again on another phone. Only you can see them. When you remove a photo or delete the transaction, the photo is deleted online too.

### What stays on your phone
- **Your profile photo** stays on your phone. It is not sent anywhere.
- **Your PIN** is kept in the phone's secure storage, in a form it cannot be recovered from. Fingerprint and face recognition are checked by the phone itself: the app never receives them.
- **Reminder notifications** are scheduled on the phone.

### Crash reports
When the app crashes or hits a serious error, it sends a technical report: where the error happened in the code, the phone's model and system, the app version, the app screen open when the error happened and the ones before it, a technical installation identifier and your account identifier (never your email). Any email address in an error message is removed before sending. These reports do not contain your amounts, notes or photos.

### Usage statistics
To learn which features are used and where the app can improve, it sends anonymous usage statistics: the screens opened and a few actions (for example "a transaction was added", "a budget was created", with only their kind: expense or income, monthly or weekly), the language, theme and default currency, the phone's model and system, the approximate country and a technical installation identifier. They **never contain your amounts, notes, account names, email or account identifier**. They do not use the phone's advertising identifier and are not used for advertising.

Along with these statistics, the app also measures its performance: how long its start-up, its first sync and its exchange-rate requests take (address without parameters, response code, size), with the phone's model and system, the network type (Wi-Fi or mobile), the carrier and the approximate country.

You can turn the statistics and these measures off at any time: Profile, Settings, Privacy, then "Share anonymous usage statistics".

### Permissions the app asks for
- **Camera and photos**: only when you add a receipt or a profile photo.
- **Notifications**: for your payment reminders.
- **Face ID / fingerprint**: only if you choose to lock the app.

## 2. Why we use this data

- To sign you in and protect your account.
- To keep your data and sync it between your devices.
- To send the emails your account needs: confirming your address, choosing a new password, changing your address.
- To find and fix crashes and errors (crash reports).
- To understand which features are used, so we can improve the app (usage statistics).

We do this because it is necessary to provide the service you ask for by using the app. For crash reports and usage statistics, it is our legitimate interest in providing an app that works and gets better; you can turn usage statistics off in the settings.

## 3. Services that help us

| Service | What it is used for | Data involved |
| :--- | :--- | :--- |
| **Firebase Authentication** (Google) | Sign-in and account emails | Email, name, Google identifier |
| **Cloud Firestore** (Google) | Syncing your data | Your financial data |
| **Cloud Storage for Firebase** (Google) | Storing receipt photos | The photos you attach to your transactions |
| **Firebase Crashlytics** (Google) | Crash and serious error reports | Technical trace of the error, phone model and system, app version, installation identifier, account identifier |
| **Google Analytics for Firebase** (Google) | Anonymous usage statistics (can be turned off) | Screens opened and kinds of actions, language, theme, default currency, phone model and system, approximate country, installation identifier. No amounts, no email, no advertising identifier. |
| **Firebase Performance Monitoring** (Google) | Performance measures (turned off with the statistics) | How long start-up, sync and exchange-rate requests take, phone model and system, network type, carrier, approximate country, installation identifier. No amounts, no email. |
| **Firebase App Check** (Google) | Checking that requests come from the official app or the account deletion page | In the app: an attestation provided by the phone (Play Integrity or App Attest), with no personal data you entered. On the deletion page: Google's reCAPTCHA Enterprise, which looks at the browser and how the page is used (IP address, technical browser information) to tell a person from a bot ([Google Privacy Policy](https://policies.google.com/privacy)) |
| **Firebase Hosting** (Google) | This website and the pages opened from emails | The technical information of any website visit (IP address) |
| **Exchange Rate API** ([open.er-api.com](https://www.exchangerate-api.com)) | Exchange rates to convert your amounts | No personal data: only a currency code. As with any website, the service sees your phone's IP address. |

Google acts as a processor: it handles this data on our behalf and following our instructions ([Firebase data processing terms](https://firebase.google.com/terms/data-processing-terms)).

## 4. Where your data is kept

Synced data is kept by Google Cloud **in the United States**. For people in the European Union, this transfer is covered by the European Commission's standard contractual clauses, included in Google's terms.

## 5. How long

Your data is kept as long as your account exists. When you delete your account, it is erased from our servers and from the phone. Google's technical backups are erased afterwards, within Google's own time limits.

Crash reports are deleted automatically after 90 days, detailed usage statistics after 2 months.

## 6. Deleting your account

You can delete your account and all your data at any time:
- **in the app**: Profile, Settings, then Delete my account;
- **on the web**, if you no longer have the app: [account deletion page]({{ '/delete-account/' | relative_url }}).

Deletion is permanent.

## 7. Your rights

You can access, correct, delete or take back your data at any time: the app lets you export all your data as a JSON file (Settings > Account > Export my data), and your transactions as a CSV file. For any other request, write to us at {{ email }}. We answer within 30 days.

If you believe your rights are not respected, you can also contact the data protection authority of your country.

## 8. Security

Exchanges with our servers are encrypted (HTTPS). Data kept on the phone is encrypted, with a key held in the phone's secure storage. On our servers, your data can only be read with your account. You can also lock the app with a PIN, your fingerprint or your face.

## 9. Children

Matumizi is not meant for children under 13, and we do not knowingly collect their data.

## 10. Changes

If this policy changes, we update the date at the top of this page. For an important change, we let you know in the app or by email.

## 11. Contact

{{ name }} — {{ email }}
