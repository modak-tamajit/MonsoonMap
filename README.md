# Monsoon Map

Monsoon Map is a native iPhone and iPad learning prototype. Change the rain scenario in fictional Kesar Lane and see how a road closure affects the trip from home to the community hall. The core drill, kit checklist and sample family messages work offline.

## Run

On a Mac, open `MonsoonMap.xcodeproj` in Xcode 27 or later. Select the **MonsoonMap** scheme, choose an iPhone or iPad simulator and press **⌘R**. The app targets iOS and iPadOS 18. Configure a development team in Signing & Capabilities to run on a physical device.

## Three-minute walkthrough

1. In **Drill**, start at **Before rain**. The open route uses the canal underpass and takes six minutes in the model.
2. Tap **Raise the water** or select **Water rising**. The underpass connection closes. The model finds the eight-minute school lane detour.
3. Tap **Test the final road closure**. The second route is cut and the map displays **No route in this drill**. Tap **Replay the drill** to begin again.
4. In **Prepare**, check off an emergency-kit item and try a family check-in scenario. The preview is labeled as a practice message. Sharing opens the system share sheet and requires a separate user action.

Kesar Lane, the routes, the water coverage and the travel times are fictional. The app has no account, GPS, network dependencies or emergency-alert integration. Official resource links open separately and require connectivity. In a real flood, follow instructions from local authorities and avoid entering floodwater. [National Institute of Disaster Management flood guidance](https://www.nidm.mha.gov.in/PDF/IEC/flood-15.pdf#page=1)

## Runtime verification on a Mac or iPhone

- Run the core route walkthrough in airplane mode. Use both the stage picker and the advance button. Check the route summary changes alongside the visual road closures.
- Toggle kit items, quit, reopen and verify the packed count persists. Preview each fictional family message, open the share sheet and cancel.
- Try the drill in light and dark appearances, on a narrow iPad window and with VoiceOver, the largest Dynamic Type setting, and Reduce Motion. Confirm every road closure and route outcome is spoken in the text summary.

Run the Foundation-only route smoke test from the project folder:

```sh
check_dir="$(mktemp -d)"
swiftc -parse-as-library MonsoonMap/FloodDrill.swift Checks/FloodDrillSmoke.swift -o "$check_dir/flood-drill-check"
"$check_dir/flood-drill-check"
```

The Windows verification covered Swift syntax, project and asset references, media decoding, and independent checks of the three routes from the source graph. Xcode compilation, the Swift smoke executable and on-device behaviour still require separate verification.

See [challenge research, safety sources and artwork provenance](CHALLENGE-NOTES.md).
