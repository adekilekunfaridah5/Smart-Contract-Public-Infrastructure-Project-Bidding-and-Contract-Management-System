# Public Infrastructure Project Bidding and Contract Management System

A comprehensive blockchain-based system for managing government construction projects from bidding to completion, ensuring transparency, accountability, and compliance.

## System Overview

This system consists of five interconnected smart contracts that manage the entire lifecycle of public infrastructure projects:

### 1. Bid Evaluation Contract (`bid-evaluation.clar`)
- Handles contractor bid submissions
- Implements transparent evaluation criteria
- Manages bid scoring and winner selection
- Prevents bid manipulation and ensures fairness

### 2. Milestone Tracking Contract (`milestone-tracking.clar`)
- Tracks project progress through defined milestones
- Manages payment releases based on completion
- Monitors project timelines and deadlines
- Handles milestone verification and approval

### 3. Materials Verification Contract (`materials-verification.clar`)
- Ensures construction materials meet environmental standards
- Verifies safety compliance and quality certifications
- Tracks material sourcing and supply chain transparency
- Manages material approval workflows

### 4. Labor Compliance Contract (`labor-compliance.clar`)
- Verifies fair wage payments to construction workers
- Monitors workplace safety compliance
- Tracks worker certifications and qualifications
- Ensures adherence to labor regulations

### 5. Change Order Management Contract (`change-order-management.clar`)
- Manages project scope changes and modifications
- Tracks budget adjustments and approvals
- Handles change request workflows
- Maintains audit trail of all modifications

## Key Features

### Transparency
- All bids, evaluations, and decisions are recorded on-chain
- Public visibility into project progress and spending
- Immutable audit trail for accountability

### Fairness
- Standardized evaluation criteria for all bids
- Automated scoring to reduce human bias
- Equal opportunity for all qualified contractors

### Compliance
- Built-in checks for labor, safety, and environmental standards
- Automated compliance monitoring and reporting
- Integration with regulatory requirements

### Efficiency
- Streamlined bidding and approval processes
- Automated milestone-based payments
- Reduced administrative overhead

## Contract Interactions

The contracts work together to provide a complete project management solution:

1. **Project Creation**: Government agencies create projects with specifications
2. **Bidding Phase**: Contractors submit bids through the bid evaluation contract
3. **Award Process**: Winning bids are selected and contracts are established
4. **Execution Phase**: Projects progress through milestones with compliance monitoring
5. **Change Management**: Any modifications are tracked and approved
6. **Completion**: Final payments and project closure

## Data Types

### Project Structure
- Project ID, name, description, budget
- Timeline, specifications, requirements
- Government agency information

### Bid Structure
- Contractor information and credentials
- Bid amount, timeline, technical proposal
- Compliance certifications

### Milestone Structure
- Milestone ID, description, completion criteria
- Payment amount, deadline, verification requirements
- Status tracking and approval workflow

## Security Features

- Multi-signature requirements for critical operations
- Role-based access control (government, contractors, inspectors)
- Fraud prevention mechanisms
- Compliance verification requirements

## Getting Started

1. Deploy all five contracts to the Stacks blockchain
2. Initialize system parameters and access controls
3. Register government agencies and contractors
4. Begin project creation and bidding processes

## Testing

The system includes comprehensive tests covering:
- Contract deployment and initialization
- Bidding workflows and evaluation
- Milestone tracking and payments
- Compliance verification
- Change order management
- Error handling and edge cases

Run tests with: \`npm test\`

## Deployment

Use Clarinet for local development and testing:
\`\`\`
clarinet console
clarinet test
clarinet deploy
\`\`\`

## License

This project is licensed under the MIT License - see the LICENSE file for details.
