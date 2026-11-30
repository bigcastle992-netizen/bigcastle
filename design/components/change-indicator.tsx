import * as React from "react"
import { cva } from "class-variance-authority"
import { cn } from "./lib/utils"

// Never rely on color alone: every direction carries a glyph and a word.
const DIRECTIONS = {
  up: { glyph: "▲", word: "상승" },
  down: { glyph: "▼", word: "하락" },
  flat: { glyph: "■", word: "보합" },
} as const

const changeVariants = cva(
  "whitespace-nowrap text-[length:var(--change-font-size)] font-[number:var(--change-font-weight)]",
  {
    variants: { direction: { up: "text-up", down: "text-down", flat: "text-flat" } },
  }
)

export type Direction = keyof typeof DIRECTIONS

export interface ChangeIndicatorProps extends React.HTMLAttributes<HTMLSpanElement> {
  direction: Direction
  /** e.g. "0.00%". Omit to show only the glyph and word. */
  value?: string
  /** Replaces the default word (상승/하락/보합), e.g. "우호적". */
  label?: string
}

export function ChangeIndicator({ direction, value, label, className, ...props }: ChangeIndicatorProps) {
  const { glyph, word } = DIRECTIONS[direction]
  return (
    <span className={cn(changeVariants({ direction }), className)} {...props}>
      <span aria-hidden="true">{glyph}</span> {value ? `${value} ` : ""}
      {label ?? word}
    </span>
  )
}
