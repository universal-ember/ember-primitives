import Component from "@glimmer/component";
import Modifier, { type ArgsFor } from "ember-modifier";
import { cell } from "ember-resources";
import { type Signature as LinkSignature } from './link';
import { type Signature as PopoverSignature } from './popover';
import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { WithBoundArgs } from "@glint/template";
type Cell<V> = ReturnType<typeof cell<V>>;
type LinkArgs = LinkSignature["Args"];
type PopoverArgs = PopoverSignature["Args"];
type PopoverBlockParams = PopoverSignature["Blocks"]["default"][0];
export interface Signature {
    Args: PopoverArgs;
    Blocks: {
        default: [
            {
                arrow: PopoverBlockParams["arrow"];
                trigger: WithBoundArgs<typeof trigger, "triggerElement" | "contentId" | "isOpen" | "setReference">;
                Trigger: WithBoundArgs<typeof Trigger, "triggerModifier">;
                Content: WithBoundArgs<typeof Content, "triggerElement" | "contentId" | "isOpen" | "PopoverContent">;
                isOpen: boolean;
            }
        ];
    };
}
export interface SeparatorSignature {
    Element: HTMLDivElement;
    Blocks: {
        default: [];
    };
}
declare const Separator: TOC<SeparatorSignature>;
export interface DisabledItemSignature {
    Element: HTMLButtonElement;
    Blocks: {
        default: [];
    };
}
/**
 * Stays focusable and in the arrow-key order, so that screen reader users
 * can find the item and hear that it is unavailable.
 * The `disabled` attribute would remove it from both.
 */
declare const DisabledItem: TOC<DisabledItemSignature>;
interface PrivateItemSignature {
    Element: HTMLButtonElement;
    Args: {
        onSelect?: (event: Event) => void;
        toggle: () => void;
        /**
         * Renders a `DisabledItem` instead.
         * `@onSelect` is not called, and a click does not close the menu.
         */
        disabled?: boolean;
    };
    Blocks: {
        default: [];
    };
}
export interface ItemSignature {
    Element: PrivateItemSignature["Element"];
    Args: Omit<PrivateItemSignature["Args"], "toggle">;
    Blocks: PrivateItemSignature["Blocks"];
}
declare const Item: TOC<PrivateItemSignature>;
interface LinkItemArgs extends LinkArgs {
    toggle: () => void;
    /**
     * Renders a `DisabledItem` instead, with no link.
     */
    disabled?: boolean;
}
interface PrivateLinkItemSignature {
    /**
     * A `<button>` when `@disabled` is `true`.
     */
    Element: HTMLAnchorElement | HTMLButtonElement;
    Args: LinkItemArgs;
    Blocks: {
        default: [];
    };
}
export interface LinkItemSignature {
    Element: PrivateLinkItemSignature["Element"];
    Args: Omit<LinkItemArgs, "toggle">;
    Blocks: PrivateLinkItemSignature["Blocks"];
}
declare const LinkItem: TOC<PrivateLinkItemSignature>;
interface PrivateContentSignature {
    Element: HTMLDivElement;
    Args: {
        triggerElement: Cell<HTMLElement>;
        contentId: string;
        isOpen: Cell<boolean>;
        PopoverContent: PopoverBlockParams["Content"];
    };
    Blocks: {
        default: [
            {
                Item: WithBoundArgs<typeof Item, "toggle">;
                DisabledItem: typeof DisabledItem;
                LinkItem: WithBoundArgs<typeof LinkItem, "toggle">;
                Separator: typeof Separator;
            }
        ];
    };
}
export interface ContentSignature {
    Element: PrivateContentSignature["Element"];
    Blocks: PrivateContentSignature["Blocks"];
}
declare const Content: TOC<PrivateContentSignature>;
interface PrivateTriggerModifierSignature {
    Element: HTMLElement;
    Args: {
        Named: {
            triggerElement: Cell<HTMLElement>;
            isOpen: Cell<boolean>;
            contentId: string;
            setReference: PopoverBlockParams["setReference"];
            stopPropagation?: boolean;
            preventDefault?: boolean;
        };
    };
}
export interface TriggerModifierSignature {
    Element: PrivateTriggerModifierSignature["Element"];
}
/**
 * Opening and closing only updates the open state attributes.
 * The click listener, the id, and the floating-ui reference are set up once per element,
 * because `setReference` rebuilds the floating modifier and restarts its `autoUpdate`.
 */
declare class TriggerModifier extends Modifier<PrivateTriggerModifierSignature> {
    #private;
    constructor(owner: Owner, args: ArgsFor<PrivateTriggerModifierSignature>);
    modify(element: HTMLElement, _: [], named: PrivateTriggerModifierSignature["Args"]["Named"]): void;
}
declare const trigger: typeof TriggerModifier;
interface PrivateTriggerSignature {
    Element: HTMLButtonElement;
    Args: {
        triggerModifier: WithBoundArgs<typeof trigger, "triggerElement" | "contentId" | "isOpen" | "setReference">;
        stopPropagation?: boolean;
        preventDefault?: boolean;
    };
    Blocks: {
        default: [];
    };
}
export interface TriggerSignature {
    Element: PrivateTriggerSignature["Element"];
    Blocks: PrivateTriggerSignature["Blocks"];
}
declare const Trigger: TOC<PrivateTriggerSignature>;
export declare class Menu extends Component<Signature> {
    contentId: string;
}
export default Menu;
//# sourceMappingURL=menu.d.ts.map