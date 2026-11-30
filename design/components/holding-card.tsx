import * as React from "react"
import { Card, CardContent, CardHeader, CardTitle } from "./ui/card"
import { Badge } from "./ui/badge"
import { ChangeIndicator, type Direction } from "./change-indicator"

export interface StockCardProps {
  name: string
  code: string
  /** "holding" = 보유, "candidate" = 새 관심 후보 */
  kind: "holding" | "candidate"
  tagLabel: string
  impact?: { direction: Direction; text: string }
  sections: { title: string; items: string[] }[]
}

export function StockCard({ name, code, kind, tagLabel, impact, sections }: StockCardProps) {
  return (
    <Card>
      <CardHeader>
        <CardTitle>
          {name} <span className="ml-1.5 text-xs font-normal text-muted-foreground">{code}</span>
        </CardTitle>
        <Badge variant={kind}>{tagLabel}</Badge>
      </CardHeader>
      <CardContent>
        {impact && <ChangeIndicator direction={impact.direction} label={impact.text} />}
        {sections.map((s) => (
          <div key={s.title} className="mt-2.5">
            <p className="text-xs font-semibold text-muted-foreground">{s.title}</p>
            <ul className="list-disc pl-[18px]">
              {s.items.map((i) => (
                <li key={i}>{i}</li>
              ))}
            </ul>
          </div>
        ))}
      </CardContent>
    </Card>
  )
}
