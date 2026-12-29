# Sailor — Support

## Before you open an issue

The [FAQ](FAQ.md) covers the questions that come up most often — most
notably:

- **Key icon on the tide dial?** → [FAQ: The tide dial shows a key icon](FAQ.md#the-tide-dial-shows-a-key-icon-what-do-i-do)
- **Wave icon on the tide dial?** → [FAQ: The tide dial shows a wave icon](FAQ.md#the-tide-dial-shows-a-wave-icon)
- **Hourglass on the tide dial?** → [FAQ: The tide dial shows an hourglass icon](FAQ.md#the-tide-dial-shows-an-hourglass-icon)
- **No sunrise/sunset?** → [FAQ: Sunrise or sunset isn't showing](FAQ.md#sunrise-or-sunset-isnt-showing)

Please skim it before opening an issue. Most "problems" are expected
behaviour and are faster to fix from the FAQ than from support.

## Open an issue

Bug reports and feature requests go through GitHub Issues:

→ **<https://github.com/theSmaw/Sailor/issues/new/choose>**

You'll be prompted to pick a template (bug report, tide question, or
feature request). The bug template asks for four things — please fill
them in, otherwise we have nothing to go on:

1. **Watch model + firmware version** (watch Settings → System → About).
2. **Sailor version** (visible in Garmin Connect Mobile → Sailor → About).
3. **What you expected to happen.**
4. **What actually happened** — plus a screenshot of the watchface if
   you can get one through Garmin Express.

## Known limitations

These are not bugs — please don't open an issue for them:

- **Sailor can't power the GPS.** Sun and tide features use the most
  recent GPS fix taken by any other on-watch use (an activity, widget,
  or the Garmin weather sync).
- **Tides refresh every ~6 hours**, not live. This keeps the watchface
  within Garmin's background-service budget.
- **Weather and wind come from Garmin's service**, which syncs from
  your phone. If the phone is offline, those fields go stale.
- **v1.0 is Fenix 8 47mm AMOLED only.** Support for the other Fenix 8
  variants is planned for v1.1.
- **Wind is in knots, always.** The sailing standard; not a setting.

## Response expectation

Sailor is maintained by one person as a hobby project. I read every
issue but response times vary — typically a few days, longer around
holidays and sailing season. Issues with good reproduction steps get
answered fastest.

Thank you for sailing with Sailor.
