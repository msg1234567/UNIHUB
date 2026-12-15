import React from 'react'
import SqlCopilot from '../../components/copilot/SqlCopilot'

const STUDENT_EXAMPLES = [
  'What is my Machine Learning attendance?',
  'Which subject has my lowest attendance?',
  'Show my overall attendance.',
  'How many credits am I studying?',
  'Show subjects with pending EST marks.',
  'Show my PCS108 MST marks.',
]

export default function AiCopilot() {
  return (
    <SqlCopilot
      role="STUDENT"
      title="AI SQL Copilot"
      subtitle="Ask natural-language questions about your simulated M.Tech. CSE attendance, examination marks, credits, and term summaries."
      examples={STUDENT_EXAMPLES}
    />
  )
}
