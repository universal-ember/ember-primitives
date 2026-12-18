import { assert as debugAssert } from '@ember/debug';
import { htmlSafe } from '@ember/template';
import { render, settled } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Popover } from 'ember-primitives';

import { resetTestingContainerDimensions, USE_ANCHOR_POSITIONING } from './test-helpers';

type Side = 'top' | 'bottom' | 'left' | 'right';
type Placement = Side | `${Side}-start` | `${Side}-end`;

/**
 * #ember-testing has a transform, which makes it the containing block
 * for fixed elements. The body is what is relative to the viewport.
 */
const body = document.body;

/**
 * Positioning is async, and test waiters do not track it.
 */
async function positioned() {
  await new Promise(requestAnimationFrame);
  await new Promise(requestAnimationFrame);
  await settled();
}

function rectOf(selector: string) {
  const element = body.querySelector(selector);

  debugAssert(`Could not find element with '${selector}'`, element);

  return element.getBoundingClientRect();
}

/**
 * The side of the reference that the popover is on, from the real rects.
 */
function sideOf(popover: DOMRect, reference: DOMRect): Side {
  if (popover.bottom <= reference.top + 1) return 'top';
  if (popover.top >= reference.bottom - 1) return 'bottom';
  if (popover.right <= reference.left + 1) return 'left';

  return 'right';
}

/**
 * Checks the arrow against the popover and the reference:
 *
 * - The arrow center is on the edge of the popover that faces the reference.
 * - On the cross axis, the arrow center is inside the overlap of the reference and the popover.
 * - For a reference that is narrower than the popover, the arrow center is at the reference center.
 * - The part of the arrow outside of the popover is visible.
 */
function assertArrow(assert: Assert, expectedSide: Side) {
  const arrow = rectOf('#arrow');
  const popover = rectOf('#content');
  const reference = rectOf('#anchor');
  const side = sideOf(popover, reference);

  assert.strictEqual(side, expectedSide, 'the popover is on the expected side');

  const center = { x: arrow.left + arrow.width / 2, y: arrow.top + arrow.height / 2 };
  const vertical = side === 'top' || side === 'bottom';

  const edge = {
    top: popover.bottom,
    bottom: popover.top,
    left: popover.right,
    right: popover.left,
  }[side];

  const main = vertical ? center.y : center.x;

  assert.ok(
    Math.abs(main - edge) <= 1,
    `the arrow center (${main}) is on the facing edge (${edge})`
  );

  const cross = vertical ? center.x : center.y;
  const [referenceStart, referenceEnd] = vertical
    ? [reference.left, reference.right]
    : [reference.top, reference.bottom];
  const [popoverStart, popoverEnd] = vertical
    ? [popover.left, popover.right]
    : [popover.top, popover.bottom];
  const overlapStart = Math.max(referenceStart, popoverStart);
  const overlapEnd = Math.min(referenceEnd, popoverEnd);

  assert.ok(
    cross >= overlapStart - 1 && cross <= overlapEnd + 1,
    `the arrow center (${cross}) is inside of the overlap (${overlapStart} to ${overlapEnd})`
  );

  if (referenceEnd - referenceStart < popoverEnd - popoverStart) {
    const referenceCenter = (referenceStart + referenceEnd) / 2;

    assert.ok(
      Math.abs(cross - referenceCenter) <= 1,
      `the arrow center (${cross}) is at the reference center (${referenceCenter})`
    );
  }

  /**
   * 2px out from the facing edge, toward the reference.
   * The rotated square reaches about 5.6px past the edge.
   */
  const outward = { top: 2, bottom: -2, left: 2, right: -2 }[side];
  const point = vertical ? { x: center.x, y: edge + outward } : { x: edge + outward, y: center.y };

  assert.strictEqual(
    document.elementFromPoint(point.x, point.y),
    body.querySelector('#arrow'),
    'the part of the arrow outside of the popover is visible'
  );
}

function sideOfPlacement(placement: Placement) {
  return placement.split('-')[0] as Side;
}

/**
 * The styles of a tooltip: padding, a border, a shadow, and a rotated square for the arrow.
 */
const CONTENT_STYLE =
  'margin: 0; padding: 6px; border: 1px solid black; background: white; box-shadow: 0 2px 8px rgb(0 0 0 / 0.3);';
const ARROW_STYLE = htmlSafe('width: 8px; height: 8px; background: red; transform: rotate(45deg);');

interface Case {
  name: string;
  placement: Placement;
  anchorStyle: string;
  contentSize: string;
  expectedSide: Side;
}

const SIDES: Side[] = ['top', 'bottom', 'left', 'right'];
const ALIGNMENTS = ['', '-start', '-end'] as const;

/**
 * The reference is in the middle of the viewport, so the popover neither flips nor shifts.
 */
const CENTERED = 'position: fixed; top: 300px; left: 400px;';

const cases: Case[] = [];

for (const side of SIDES) {
  const vertical = side === 'top' || side === 'bottom';

  for (const alignment of ALIGNMENTS) {
    const placement = `${side}${alignment}` as Placement;

    cases.push(
      {
        name: `${placement}, with a reference narrower than the popover`,
        placement,
        anchorStyle: `${CENTERED} width: 40px; height: 20px;`,
        contentSize: vertical ? 'width: 120px; height: 30px;' : 'width: 80px; height: 60px;',
        expectedSide: side,
      },
      {
        name: `${placement}, with a reference wider than the popover`,
        placement,
        anchorStyle: vertical
          ? `${CENTERED} width: 200px; height: 20px;`
          : `${CENTERED} width: 40px; height: 120px;`,
        contentSize: vertical ? 'width: 80px; height: 30px;' : 'width: 80px; height: 40px;',
        expectedSide: side,
      }
    );
  }
}

const flips: Record<Side, { anchorStyle: string; expectedSide: Side }> = {
  top: {
    anchorStyle: 'position: fixed; top: 4px; left: 400px; width: 40px; height: 20px;',
    expectedSide: 'bottom',
  },
  bottom: {
    anchorStyle: 'position: fixed; bottom: 4px; left: 400px; width: 40px; height: 20px;',
    expectedSide: 'top',
  },
  left: {
    anchorStyle: 'position: fixed; top: 300px; left: 4px; width: 40px; height: 20px;',
    expectedSide: 'right',
  },
  right: {
    anchorStyle: 'position: fixed; top: 300px; right: 4px; width: 40px; height: 20px;',
    expectedSide: 'left',
  },
};

for (const side of SIDES) {
  cases.push({
    name: `${side}, after a flip`,
    placement: side,
    anchorStyle: flips[side].anchorStyle,
    contentSize: 'width: 120px; height: 60px;',
    expectedSide: flips[side].expectedSide,
  });
}

cases.push(
  {
    name: 'bottom, after a shift away from the left edge',
    placement: 'bottom',
    anchorStyle: 'position: fixed; top: 300px; left: 4px; width: 40px; height: 20px;',
    contentSize: 'width: 200px; height: 30px;',
    expectedSide: 'bottom',
  },
  {
    name: 'bottom, after a shift away from the right edge',
    placement: 'bottom',
    anchorStyle: 'position: fixed; top: 300px; right: 4px; width: 40px; height: 20px;',
    contentSize: 'width: 200px; height: 30px;',
    expectedSide: 'bottom',
  },
  {
    name: 'right, after a shift away from the top edge',
    placement: 'right',
    anchorStyle: 'position: fixed; top: 4px; left: 400px; width: 40px; height: 20px;',
    contentSize: 'width: 80px; height: 200px;',
    expectedSide: 'right',
  }
);

module.if('<Popover> arrow position', USE_ANCHOR_POSITIONING, function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    resetTestingContainerDimensions();
  });

  for (const testCase of cases) {
    test(testCase.name, async function (assert) {
      const { placement } = testCase;
      const anchorStyle = htmlSafe(testCase.anchorStyle);
      const contentStyle = htmlSafe(`${CONTENT_STYLE} ${testCase.contentSize}`);

      await render(
        <template>
          {{#in-element body insertBefore=null}}
            <Popover @placement={{placement}} as |p|>
              <div id="anchor" style={{anchorStyle}} {{p.reference}}></div>
              <p.Content id="content" style={{contentStyle}}>
                <div id="arrow" style={{ARROW_STYLE}} {{p.arrow}}></div>
              </p.Content>
            </Popover>
          {{/in-element}}
        </template>
      );
      await positioned();

      assertArrow(assert, testCase.expectedSide);
    });
  }

  /**
   * A button with its tooltip inside of it, so the reference is an ancestor of the popover.
   */
  for (const placement of ['top', 'bottom'] as const) {
    test(`${placement}, with the popover inside of the reference`, async function (assert) {
      const anchorStyle = htmlSafe(`${CENTERED} width: 45px; height: 36px;`);
      const contentStyle = htmlSafe(`${CONTENT_STYLE} width: 80px; height: 30px;`);

      await render(
        <template>
          {{#in-element body insertBefore=null}}
            <Popover @placement={{placement}} as |p|>
              <button id="anchor" type="button" style={{anchorStyle}} {{p.reference}}>
                label
                <p.Content id="content" style={{contentStyle}}>
                  tip
                  <div id="arrow" style={{ARROW_STYLE}} {{p.arrow}}></div>
                </p.Content>
              </button>
            </Popover>
          {{/in-element}}
        </template>
      );
      await positioned();

      assertArrow(assert, sideOfPlacement(placement));
    });
  }
});
