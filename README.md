# Brick

**Take control of your screen time by temporarily locking yourself out of distracting apps.**

Brick lets you "brick" your phone - blocking apps you choose for a set period. The only ways to unlock early are scanning a printed QR code or using one of your 5 emergency exits.

---

> [!WARNING]
> Brick is not available on testflight, or the App Store. While I do have a paid Apple Developer License, I am not interested in putting this app on the App Store currently. I may do this in the future, I may not. If you are interested in using this app for free on the App Store, please open an issue. If enough issues are made, I will put the effort in.

## How It Works

### 1. Create Blocking Profiles
Set up profiles like "Focus Mode", "Sleep", or "Work" - each with its own set of apps to block.

### 2. Print Your Unlock QR Code
Brick generates a unique QR code. Print it and store it somewhere inconvenient (at work, in a drawer, with a friend). This is your escape hatch.

### 3. Brick Your Phone
Select a profile, choose how long (up to 24 hours), and hit "Brick My Phone". The selected apps will be blocked until:
- The timer runs out
- You scan your QR code
- You use an emergency exit

---

## Features

| Feature | Description |
|---------|-------------|
| **Profiles** | Save groups of apps to block together |
| **QR Unlock** | Print a QR code to unlock early |
| **Emergency Exits** | 5 lifetime exits for true emergencies |
| **24-Hour Max** | Safety limit prevents indefinite locks |
| **Persistent Blocking** | Apps stay blocked even if you delete Brick |

---

## Safety Features

- **Maximum 24-hour lock** - You can never lock yourself out forever
- **5 Emergency exits** - For genuine emergencies when you can't get to your QR code
- **Phone & Messages always work** - iOS ensures you can always make emergency calls

---

## Tips for Success

1. **Print your QR code first** - Don't brick without an escape plan
2. **Store the QR somewhere inconvenient** - The friction is the point
3. **Start small** - Try 30 minutes before committing to hours
4. **Save emergency exits** - They don't regenerate, use them wisely

---

## FAQ

**Q: What if I delete the app?**  
A: The app blocks persist! iOS Screen Time restrictions stay active even after app deletion. You'll need to reinstall Brick and scan your QR code.

**Q: Can I block Settings or Phone?**  
A: No - iOS prevents blocking essential system apps for safety.

**Q: What if I lose my QR code?**  
A: Use an emergency exit, or wait for the timer to expire (max 24 hours).

**Q: Can I get more emergency exits?**  
A: No - the 5 exits are lifetime. This is intentional to prevent abuse.

---

## Requirements

- iPhone with iOS 16.0 or later
- Screen Time permissions enabled

---

## For Developers

See [DEVELOPMENT.md](DEVELOPMENT.md) for build instructions and technical documentation.

---

## License

MIT License
