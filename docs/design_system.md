# TripQuickly design system

These colours and styles come from the website (`website/frontend/html/index.html` and its `css` folder), so the app and the site look alike.

In code, the colours are in `lib/core/theme/app_colors.dart` and the theme is in `lib/core/theme/app_theme.dart`. Screens should read colours from the theme, not write hex values of their own.

## Colours

| Name | Hex | Used for |
|---|---|---|
| Navy | `#04356D` | Headings, OTP digits, end of the button gradient |
| Royal blue | `#064E9F` | Pressed or alternative gradients |
| Blue | `#0071BA` | Start of the button gradient, onboarding flight line |
| Teal | `#157CA0` | Links, focused fields, ticked boxes, `+91` |
| Lagoon | `#1F8BBB` | End of the header gradient |
| Cyan | `#61D0F7` | Links and focus in dark mode |
| Sky | `#76C4F2` | Light accents |
| Pale sky | `#DFF3FE` | Soft panels |
| Mist | `#F5FBFF` | Very light backgrounds |
| Gold | `#F7B500` | Last onboarding page only |
| Amber | `#FF8A00` | Last onboarding page only |
| Error | `#D93025` | Error text and borders |
| Success | `#1A7F37` | Confirmations |
| Ink | `#222222` | Main text |
| Grey | `#6F6F6F` | Secondary text and labels |
| Border | `#C8C8C8` | Field borders |

The website has no dark mode. The app's dark colours (`#061A33`, `#0D2A4D`, `#3A5A80`) are deeper shades of its navy.

## Gradients

| Name | Colours | Direction | Used for |
|---|---|---|---|
| Button | `#0071BA` → `#04356D` | Left to right | Onboarding Next button |
| Raised | `#76C4F2` → `#0071BA` (32%) → `#04356D`, or `#064E9F` in dark mode | Left to right | Main and slide buttons |
| Hero | `#04356D` → `#0071BA` (70%) → `#1F8BBB` | Top left to bottom right | Login screen headers |
| Highlight | `#61D0F7` → `#76C4F2` | Left to right | Trail of the slide button, coins, referral, booking progress, Next button flash |
| Gold | `#F7B500` → `#FF8A00` | Left to right | Let's Start on the last onboarding page only |

Put navy text on the highlight and gold gradients; white is hard to read there. Orange and gold are not brand colours, so nothing else uses them.

## Type

The font is Lato, with sans-serif as the fallback.

| Text | Size | Weight |
|---|---|---|
| Screen title | 24 | Black (900) |
| Button | 18 | Bold (700) |
| Mobile number | 18, letter spacing 1 | Bold (700) |
| Referral code | 17, letter spacing 1.5 | Bold (700) |
| Body and subtitle | 15 | Regular (400) |
| Field label | 14 | Bold (700) |
| Terms note | 13 | Regular (400) |

## Shapes

| Element | Style |
|---|---|
| Main button | `raised` gradient with white text, corner radius 18, small soft shadow, standing 5 above a royal blue edge, inside a 4-segment outline. For moving to another page |
| Slide button | The same, with a white handle that is dragged to the end. For everything that sends or saves |
| Sign-in field | Corner radius 16, icon on the left, label inside the box |
| Trip card | Photo, dates and status, then an outlined and a filled blue pill button |
| Package Categories (Home) | Icon tabs: a 44 px ringed circle with the name below. A glowing blue gradient tile (corner radius 22) with a small pointer slides behind the open tab, whose circle turns white. Sub-categories as chips below, then the top nine packages in rows of three as small package tiles: corner radius 16, 30 px arrow button |
| Package tile (Holiday Packages on Home) | The explore card made smaller: corner radius 22, 42 px arrow button. Discount at the top left, wishlist button at the top right; place, days and what is included at the bottom; the package price below the photo. 16 in a grid, mixed by destination, two in a row, four on tablets |
| Deal deck (Best Deals on Home) | A stack of photo cards, corner radius 28. The front one has a white name, place, old price with a red line, discount box and large price at the top, and a white pill button with a round wishlist button at the bottom. The next two show 22 px of their left edge with a white handle. A swipe to the right takes the front card away, a swipe to the left brings it back. The eight biggest discounts |
| Sale price (packages, hotels and homestays) | Discount in white on a `sale` red box (corner radius 4) at the top left of the photo. Old price in grey with a `sale` red line through it, then the price in large figures. Places to stay have a small "/ night" after it. The listing's own page has the box next to the old price. The only place for `sale` red |
| Explore card (not on Home at the moment) | Photo with a cut-out lower right corner holding a round `raised` arrow button |
| Offer Zone (Home, above Where 2 Go) | Slides with corner radius 24 in the blue gradients (`highlight` with navy text for rewards): label, large headline, details and a pill button on the left, an animated illustration or photo in a white circle on the right. Soft circles float and a shine passes over. Moves on every 5 seconds or with a finger, without an end; the mark of the open slide fills up in that time. Still when animations are off |
| Home service tabs | Package, Hotel, Homestay and Visa as folder tabs, each with its animated illustration in a ringed circle and its name in white. The open tab is one shape with the `blue` to `royalBlue` panel below it; the others are glass with a thin fading edge. Changing tab takes 480 ms: the shape glides over while the sections slide sideways |
| Package type tabs (Package on Home) | Group Package and Personal Package side by side in a 58 px box in the card colour, 1.5 px sky border, corner radius 18. A `blue` to `royalBlue` shape glides to the open one in 480 ms while all sections below slide sideways. Only under the Package service tab |
| Section shades (`sectionTint`) | `paleSky`, `paleSkyLight` and white (dark mode: `nightRaised`, `nightSoft`, `nightHigh`) take turns, so that neighbours never look the same. As bands from edge to edge, with square corners and no gap, on Home, Explore and Destinations (`Bands`, `AppPage.bands`), as the colour of the cards on every other page (`tintCards`), and as the colour of list rows |
| Top Destinations (Home) | Centred title, then photo cards with corner radius 14 fanned out: one upright in front, one leaning away on each side. Slides on every 4 seconds or with a finger, without an end; a side card comes to the front when tapped |
| Photo ring (Package, Hotel and Homestay on Home, below Top Destinations) | Eight leaning square photos with very round (superellipse) corners and the place name circle round an outlined card-colour button with the category icon, which opens the full list. Turns once in 50 seconds or with a swipe; a photo opens its package or stay. Still when animations are off |
| Where 2 Go (last on Home) | Two staggered columns of cards with corner radius 14 and different heights, three on tablets. Destinations and rated hotels have white text on the photo; packages, homestays and visas have the name, details and price below it; collections are darkened, with an outlined count. Things to book keep the wishlist button, and the discount at the top left. No photo comes twice in one tab |
| Stay tile (Hotel and Homestay on Home) | The package tile with the name of the place to stay, its rating when known, the same discount box, and the same price below |
| Visa countries page | `hero` header with rounded bottom corners: category name, its illustration in a ringed circle, and a search field. Then the destinations in a grid |
| Place card | 1.5 px sky border, corner radius 22, photo with the category icon in a ring on its lower edge, then name, region, what there is and the lowest price. Two in a row, four on tablets |
| Category section (not on Home at the moment) | Icon on a `hero` square, title, tagline and View all, above a row of destination cards. Every other section has a tinted background |
| Bottom bar | Floating bar in the card colour (white, or raised night blue), corner radius 16. The open tab has a `primary` icon with a 40% tint in a round button centred on the top edge, above a smooth cut-out, and a bold name. Changing tab takes 480 ms: the button travels over while the pages slide side by side |
| Category tab (`CategoryTab`) | Package, Hotel and Homestay as underlined tabs, with Group and Personal Package below for packages. On the left a `paleSky` list (84 px, 108 px on tablets) of categories, then destinations; the open one has the page colour and round joints. On the right For You (gradient cards and destinations), or a `hero` banner that opens everything, with grids of small photos or icons, three in a row, divided by thin lines |
| Destination card | Photo with a navy shadow falling from the top edge and a white name on a blue tag at the top right. What there is and the lowest price below |
| Tickets (`ListingTickets`) | All lists of packages and stays: a travel ticket in the next section shade, corner radius 22. Photos to swipe on top (discount, wishlist button, length or class, dots), then name, rating, place, route and facts as pills. Below a dashed tear line with a half circle cut from both sides: the price and a `button` gradient button. Two columns on tablets |
| Lists page (`ListingsScreen`) | The folder tabs of Home for Package, Hotel and Homestay, with smaller pictures (`ListingsHeader`). Their blue panel is as high in every section. It holds Group and Personal Package, or the tagline of hotels and homestays, and the views: listing, destinations and categories, with a `cyan` line below the open one |
| Categories (`AllCategories`, `CategoryScreen`) | A blue banner (`BrowseBanner`) for each category. A tap shows its sub-categories below it, three in a row (`BrowseGrid`). Those open a page with the path back, the categories inside behind a `Sub-categories (n)` row that is closed at first (`SubCategories`), then what can be booked. Photos in the grid have a light blue shade rising from the bottom and a soft `sky` shadow. They get smaller at each level: 50, 44 and 36 px (`categoryPhotoSize`) |
| Places (`PlaceTile`, `PlaceScreen`) | A photo with the name and how much there is over it, smaller at each level: two in a row for destinations, three for areas, four for places (three on the smallest phones; twice as many on tablets). The white pill counts the places inside. Each page has the path back at the top, the places inside, then what can be booked there. All, India and International above the first level |
| Results (`ListingResults`) | A bar of pills (`BarChip`) stays at the top while scrolling: Filters, Sort and one-tap filters. Below it the number found, the lowest price, and the view switch: tickets, two tiles in a row or three (twice as many on tablets). The view is the same for every list. The filter sheet counts each option and its button says how many will show. Also for search results and category lists |
| Search page (`SearchPage`) | From the search icon in an app bar: the same fields as the search sheet, with Package, Hotel and Homestay tabs and places to choose with one tap |
| Coin badge (`CoinAvatar`) | The TQ Coins in `navy` on a `cyan` pill at the foot of the profile photo. From 10,000 it is shortened, such as 12K |
| Explore (`ExploreTab`) | Everything at a glance. A search box, then four `hero` cards (`GlanceCard`) with the number of packages, hotels, homestays and visa countries, which scroll to their part. Each part has its ringed picture, name and View all, every category as a 44 px ringed icon (`GlanceIcons`, five in a row), and every destination as a level 3 photo tile. Packages have the Group and Personal Package tabs. Visa categories are the kinds of service (`VisaKind`). Below the destinations each part has rows of 164 px package and stay tiles, as in the grid view, that scroll sideways (`ListingRow`; visa services look the same): best selling, best deals, and everything with one-tap filters (`EveryListing`). Visa has all its services and Enquire Now. The Offer Zone is above the parts, and what was opened last below the cards at the top |
| Search sheet (`openSearch`) | A standard bottom sheet for the section that is open: Group and Personal Package tabs for packages, one outlined card of fields (label with an arrow, 22 px value, note), and the main raised button. Explore has no open section, so there the sheet starts with Package, Hotel and Homestay tabs. The dates and guests go on to the booking |
| Best Selling (Home) | Four tickets from the lists, just above the Offer Zone. Examples until bookings are counted |
| My Trips (`TripsTab`, `TripCard`) | The section tabs of the Category page (`SectionTabs`): Package, Hotel and Homestay with a line under the open one, and Group and Personal Package below. Then three pills: Ongoing, Completed and Cancelled. It opens on the newest open booking. Each booking is a white card: a pale top with photo, name and status (tap for details), the facts in 2 columns (3 on tablets), and outlined buttons with the main one filled. A package that is not paid at once also has `PartPayments`: a green progress bar and four payments, each paid (invoice), due (pay) or upcoming (locked). A table on tablets |
| Status label (`SoftPill`) | The word in its colour on a 12% shade of it: green for paid and confirmed, `due` (brown-orange) for due and part paid, red for cancelled |
| My Profile | A blue photo card, then two cards: Personal Details (white fields with the name above, the locked login number, three gender buttons; two columns on tablets) with Save Changes and Discard, and Account Security |
| My TQ Coins and Refer a Friend (`coin_widgets.dart`) | The same page for both: a large `highlight` card (balance or referral code), two totals, what a coin is worth, boxes on how to earn, and the history with green arrows for coins that came in and red ones for used coins |
| Card title (`CardHeading`), small button (`PillButton`) | An icon, an 18 px title and a note at the top of a card. A 44 px rounded button: filled for the main thing to do, outlined for the others |
| Hotel, homestay and package page (`ListingPage`) | Photos over the top 44%, ending in a curve, with a 64 px `navy` wishlist button on it. On top, fixed: round see-through back and share buttons with a white pill between them for dates and guests; the bar turns `navy` once the photo is gone. Then, on the plain page: name and place with the rating in an outlined box; up to four facts of the chosen room with thin lines between them; price per night with Select Room; about, with Read more; and rows of chips for the check-in day and nights, the chosen one filled `navy` (`royalBlue` on dark). Below, outlined white cards on white (`nightRaised` on `night`). At the bottom a bar with 26 px top corners, the total with taxes, and Confirm Booking |
| Hotel page sections | One titled card each, in this order: amenities as round icons in a grid; stars and category chips; rooms; extras; address; contact details; map; highlights; nearby places with distances; policy; reviews. Tabs under the top bar jump to them once the photo is gone. Parts the hotel has not filled in are left out |
| Package page sections | The same first part, with the days and what is included as facts, the package price, View Itinerary, the route, and only a start date. Then cards: included as round icons and a list; not included; highlights; itinerary by day; policy; then similar tours |
| Room card | Photo, then icon, label and value pairs in two columns (room type, bed, view, guests, inventory), room amenities, and a row per plan: meals, AC, cancellation and payment on the left, price and Book on the right. The chosen plan is tinted `mist`. Five rooms or fewer left are shown in the error colour |
| Hotel map | A drawn map that stands for no real streets, with a pin and the hotel name. View map and Directions open the map app |
| Home header | A dark bar (`night` to `navy`) with the logo and the circling plane on the left; wishlist, notifications and profile photo on the right, with counts in cyan. Then the service tabs, and the blue panel with the moving scenery, the greeting and the search box |
| Sign-in header | Logo with a circling plane, white headline with one phrase in cyan, Lottie animation on the right, second card edge behind the sheet |
| Text field | Corner radius 14, 1 px border, 2 px teal border when focused |
| Mobile number field (`PhoneField`) | Flag, calling code and an arrow in front, then a thin line and the number. A tap on the flag opens a sheet with all countries, the popular ones first, and a search by name or code |
| OTP box | 58 × 62, corner radius 14, bold 26 digits |
| Form sheet | Top corner radius 28 |
| Logo | White circle with a soft shadow |

## Login rules

These match `js/login.js` on the website:

- **Mobile number:** India (+91) is chosen at first: 10 digits, starting with 6 to 9. A pasted country code or leading `0` is removed. Numbers from other countries are kept and sent as `+` code number (`PhoneNumber`), which the backend accepts.
- **OTP:** 4 digits. It can be sent again after 30 seconds.
- **Referral code:** optional, exactly 8 letters or numbers, in capitals. The field opens when the box is ticked, and the code is sent only while the box stays ticked.
- **Referral reward:** 200 TQ Coins each for the new user and their friend.

These are new in the app, because the website has no passwords:

- **Password:** at least 8 characters, with a letter and a number.
- **Forgot password:** mobile number, then OTP, then new password.

## App screens

| Part | Rule | Code |
| --- | --- | --- |
| Page | `hero` gradient title bar, `mist` background (light) or `night` (dark), content up to 720 px wide | `shared/widgets/app_page.dart` |
| Card | 18 px corners, thin border, no shadow | `cardTheme` in `core/theme/app_theme.dart` |
| Main action | One `raised` gradient button, fixed to the bottom of the page | `shared/widgets/gradient_button.dart` |
| Highlight | Trail of the slide button, coins, referral and booking progress only, always with navy text | `AppGradients.highlight` |
| Price | Navy (light) or white (dark), black weight, with the old price above it in grey with a red line through it | `shared/widgets/listing_card.dart` |

### Booking rules

The payment plan and cancellation charges are in
`lib/features/bookings/data/booking_rules.dart`, and match the website and the
backend README.
