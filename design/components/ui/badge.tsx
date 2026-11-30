import * as React from "react"
import { cva, type VariantProps } from "class-variance-authority"
import { cn } from "../lib/utils"

const badgeVariants = cva(
  "inline-block border border-current px-2 py-0.5 rounded-[var(--tag-radius)] text-[length:var(--tag-font-size)] font-[number:var(--tag-font-weight)]",
  {
    variants: {
      variant: {
        holding: "text-primary",
        candidate: "text-accent",
      },
    },
    defaultVariants: { variant: "holding" },
  }
)

export interface BadgeProps
  extends React.HTMLAttributes<HTMLSpanElement>,
    VariantProps<typeof badgeVariants> {}

function Badge({ className, variant, ...props }: BadgeProps) {
  return <span className={cn(badgeVariants({ variant }), className)} {...props} />
}

export { Badge, badgeVariants }
