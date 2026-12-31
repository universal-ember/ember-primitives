export declare const USE_ANCHOR_POSITIONING: boolean;
/**
 * Each of these browser bugs moves or hides a floating element at the wrong time.
 */
export declare function warnAboutBrowserBugs(): void;
/**
 * Each of these properties makes the floating element the containing block of the arrow.
 * The reference element is then outside of that block, so the browser ignores the anchor of the arrow.
 */
export declare function warnAboutArrowContainingBlock(floating: HTMLElement): void;
//# sourceMappingURL=anchor-positioning.d.ts.map