# Swift Student Challenge 2027 review

## Design references

- **Asuo** is the closest precedent. Karen-Happuch Peprah Henneh’s 2026 Distinguished Winner used flood data and routing to support real emergencies. Monsoon Map uses a fictional graph to help a household rehearse before an emergency. The meaningful interaction is watching a short path disappear and seeing the model report no route when the last connection closes. [Apple’s 2026 winner profiles](https://www.apple.com/newsroom/2026/05/ai-meets-accessibility-in-this-years-swift-student-challenge/)
- The drill runs immediately and every stage has a text equivalent to the map, with road names, route order and closure status. Closed roads use dashed strokes and an X marker, alongside a distinct colour. The stage picker uses a menu at accessibility text sizes, and the programmatic scroll respects Reduce Motion. [Apple accessibility guidelines](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Apple onboarding guidelines](https://developer.apple.com/design/human-interface-guidelines/onboarding)
- The emergency kit adapts general Government of India preparedness material. Real-emergency advice appears separately from the fictional routes and check-in messages. [NCDC flood advisory](https://ncdc.mohfw.gov.in/wp-content/uploads/2024/08/Health-impacts-of-Flood-during-Monsoon-season-2024.pdf#page=11), [NIDM flood safety sheet](https://www.nidm.mha.gov.in/PDF/IEC/flood-15.pdf#page=1)

## Practice judging review

1. **Creativity.** The strongest moment is the final closure. The user sees that finding a longer route and having no route are different outcomes. For a student-led entry, a real observation about how their household prepares for rain could shape the drill and the practice messages.
2. **Technical accomplishment.** The shortest-route search uses the same road graph as the map. Closures remove links before routing, and the final stage returns no route. The drawn canal is an illustration of the scenarios. Ground elevation, live forecasts and flood propagation are outside the model.
3. **Written responses.** The entrant can describe their actual role, why they chose a rehearsal, and what changed after usability testing. Their written responses are their own work.

This is an AI-built learning prototype. Apple’s 2027 rules allow AI assistance with specific tasks and require full disclosure, significant individual contribution and technical understanding. Apple asks for a three-minute offline experience built and run with Xcode 27 or Swift Playground 4.7 or later. [Official 2027 terms](https://developer.apple.com/swift-student-challenge/policy/), [Preparation guide](https://developer.apple.com/swift-student-challenge/get-ready/)

## Prototype provenance

Codex researched the official references, drafted the fictional setting and sample check-ins, and wrote the Swift code, project files, smoke test and documentation. The map geometry is drawn in SwiftUI and is fictional. The hero and icon were made with built-in ImageGen. No external map tiles or event data are bundled.

### Saved artwork and prompts

**`MonsoonMap/Assets.xcassets/MonsoonHero.imageset/monsoon-hero.jpg`**

> Wide landscape 3:2 editorial gouache illustration for the hero of an iPhone monsoon flood preparedness training app. A fictional Indian neighborhood from a slightly elevated street view as a heavy monsoon rain arrives. Deep midnight indigo and petrol teal storm clouds, rainy terracotta roofs, tiny warm amber lit windows, soft rain, hints of a canal reflecting light on the RIGHT side. Atmosphere serious and calm, beautiful detailed screenprint-like gouache texture. Place the most recognizable architectural details on the right half; reserve left half and lower center mostly dark and low-detail for large white interface text added separately. No people, no emergency crews or danger scenes, no symbols, no maps, no text, no logos, no watermark, no UI. Art full bleed.

**`MonsoonMap/Assets.xcassets/AppIcon.appiconset/app-icon.png`**

> Square 1:1 opaque iOS app icon artwork, clean original symbol for Monsoon Map. Single pale aqua raindrop silhouette centered, with a simple dark navy winding route cut into the inside of the drop and a small amber destination dot inside its upper-right. Bold clean shapes, subtle editorial gouache paper texture in the colored shape, solid very dark petrol-navy background full-bleed to all four square corners. Central symbol takes around 61% of frame, legible as a small icon. No embedded interface, no text, no letters, no labels, no watermark, no shadows, no outer border or rounded corners.
