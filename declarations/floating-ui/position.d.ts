export type Side = 'top' | 'right' | 'bottom' | 'left';
export type Alignment = 'start' | 'end';
export type Placement = Side | `${Side}-${Alignment}`;
export type Padding = number | Partial<Record<Side, number>>;
export type OffsetOptions = number | {
    mainAxis?: number;
    crossAxis?: number;
};
export interface FlipOptions {
    /**
     * Distance to keep from the viewport edges, on the side of the reference.
     * Use this for space that a sticky header takes up.
     */
    padding?: Padding;
}
export interface ShiftOptions {
    /**
     * Distance to keep from the viewport edges, along the reference.
     */
    padding?: Padding;
}
interface Layout {
    offsetOptions?: OffsetOptions;
    flipOptions?: FlipOptions;
    shiftOptions?: ShiftOptions;
}
export declare function sideOf(placement: Placement): Side;
/**
 * The placements to try, best first.
 *
 * Native shift does not follow a scroll, and fallbacks do.
 * So the other alignments on the same side come before the opposite side.
 */
export declare function placementsFor(placement: Placement, isReferenceClipped: boolean): Placement[];
export declare function setupFloating(floating: HTMLElement, reference: HTMLElement | SVGElement, layout: Layout): () => void;
export declare function applyPlacements(floating: HTMLElement, placements: Placement[]): void;
/**
 * This is `fixed`, because `absolute` makes the popover the containing block,
 * and an element can only anchor to what is inside of its containing block.
 */
export declare function applyArrow(arrow: HTMLElement): () => void | undefined;
export {};
//# sourceMappingURL=position.d.ts.map