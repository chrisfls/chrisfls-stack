## ADDED Requirements

### Requirement: Brainstorm offers several blind designs

With its approaches, `brainstorm` SHALL offer `best-of 3 & combine`, in which several agents each make a whole design from the agreed requirements and the best parts are combined, and SHALL say what it costs. It SHALL leave the offer out of a small change, or one with a single right answer. It MUST NOT start the agents before the user takes the offer. The combined design SHALL go through the same review and approval as an approach that the user picks.

#### Scenario: The design is open

- GIVEN the requirements of a new page are agreed, and how it looks and works is open
- WHEN `brainstorm` proposes its approaches
- THEN it offers `best-of 3 & combine` beside them, with its cost, and starts nothing

#### Scenario: The user takes the offer

- GIVEN `brainstorm` offered `best-of 3 & combine`
- WHEN the user takes it
- THEN each agent's brief holds the agreed requirements and none of the approaches, and the user reviews the combined design in parts before approving it

#### Scenario: The change is small

- GIVEN the user asks `brainstorm` about one new option of a command
- WHEN it proposes how to do it
- THEN it makes no such offer
