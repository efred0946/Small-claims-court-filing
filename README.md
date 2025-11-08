# Small Claims Court Filing

## Overview

The Small Claims Court Filing system is a blockchain-based legal services platform designed to streamline small claims submissions, hearing scheduling, and judgment collection tracking. Built on the Stacks blockchain using Clarity smart contracts, this decentralized solution provides transparency, efficiency, and immutable record-keeping for the entire small claims court process.

## Purpose

Small claims courts handle disputes involving relatively small amounts of money, typically without extensive legal procedures. This system addresses:

- **Case filing automation**: Streamline the submission of small claims cases
- **Hearing coordination**: Manage hearing schedules and notifications
- **Service tracking**: Monitor service of process for legal compliance
- **Judgment recording**: Maintain immutable records of court decisions
- **Collection coordination**: Track payment collections and compliance

## System Architecture

### Core Components

1. **Case Filing Module**
   - Submit new small claims cases with full documentation
   - Track filing status and case numbers
   - Maintain claimant and defendant information
   - Store claim amounts and case details

2. **Hearing Scheduler**
   - Schedule court hearing dates
   - Coordinate with parties and court calendars
   - Send automated notifications
   - Track hearing outcomes

3. **Service of Process Tracker**
   - Record service attempts and completions
   - Maintain proof of service documentation
   - Ensure legal compliance requirements
   - Track service timelines

4. **Judgment Recorder**
   - Record court judgments and decisions
   - Store judgment amounts and terms
   - Maintain appeal deadlines
   - Generate judgment documentation

5. **Payment Collection Coordinator**
   - Track payment schedules and due dates
   - Record payment receipts
   - Monitor compliance with payment plans
   - Generate collection reports

## Smart Contract Features

### Small Claims Manager Contract

The `small-claims-manager` contract implements the following functionality:

- **Case Filing**: Submit claims with claimant, defendant, amount, and description
- **Hearing Scheduling**: Set and manage hearing dates for filed cases
- **Service Recording**: Document service of process with date and method
- **Judgment Entry**: Record court decisions with amounts and payment terms
- **Payment Tracking**: Monitor payment collections and outstanding balances
- **Status Management**: Track case lifecycle from filing to completion
- **Authorization**: Role-based access control for court staff and administrators
- **Data Integrity**: Immutable audit trail for all case activities

## Technical Specifications

### Technology Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Data Structure**: Map-based storage for efficient queries

### Data Models

- **Case Records**: Case ID, claimant, defendant, claim amount, description, filing date, status
- **Hearing Records**: Hearing ID, case ID, hearing date, location, outcome
- **Service Records**: Service ID, case ID, service date, method, recipient, result
- **Judgment Records**: Judgment ID, case ID, judgment amount, payment terms, judgment date
- **Payment Records**: Payment ID, case ID, payment amount, payment date, balance remaining

## Use Cases

### Individual Claimants

- File small claims cases electronically
- Track case status in real-time
- Receive hearing notifications
- Access judgment records
- Monitor payment collections

### Court Administrators

- Manage case filings efficiently
- Schedule hearings across multiple courtrooms
- Track service of process compliance
- Record judgments systematically
- Generate court reports and statistics

### Legal Service Providers

- Assist clients with case filing
- Monitor case progress for multiple clients
- Coordinate service of process
- Track judgment enforcement
- Manage payment collections

### Collection Agencies

- Access judgment information
- Track payment obligations
- Monitor debtor compliance
- Generate collection reports
- Coordinate with creditors

## Getting Started

### Prerequisites

- Clarinet (latest version)
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/[username]/Small-claims-court-filing.git

# Navigate to the project directory
cd Small-claims-court-filing

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Running Tests

```bash
# Execute all tests
clarinet test

# Run specific test file
clarinet test tests/small-claims-manager_test.ts
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Functions

### Public Functions

- `file-case`: Submit a new small claims case
- `schedule-hearing`: Set hearing date for a case
- `record-service`: Document service of process
- `enter-judgment`: Record court judgment
- `record-payment`: Track payment received
- `update-case-status`: Modify case status
- `get-case-info`: Retrieve case details
- `get-hearing-info`: Access hearing information

### Administrative Functions

- `authorize-clerk`: Grant court clerk permissions
- `revoke-authorization`: Remove clerk permissions
- `update-court-info`: Modify court system details
- `generate-case-number`: Create unique case identifiers

### Read-Only Functions

- `get-case-details`: Query complete case information
- `get-pending-hearings`: List scheduled hearings
- `get-judgment-balance`: Check outstanding payment balance
- `get-case-history`: Retrieve case activity timeline
- `is-service-completed`: Verify service of process status
- `get-payment-schedule`: View payment plan details

## Security Considerations

- All case operations require proper authorization
- Sensitive information is stored securely
- Immutable audit trail prevents record tampering
- Role-based access control for court staff
- Input validation prevents malicious entries

## Benefits

### For Claimants

- Streamlined filing process
- Real-time case tracking
- Transparent hearing schedules
- Easy access to records
- Automated notifications

### For Courts

- Reduced paperwork and administrative burden
- Improved case management efficiency
- Better scheduling coordination
- Comprehensive audit trails
- Enhanced reporting capabilities

### For Legal System

- Increased transparency and accountability
- Faster case resolution
- Improved compliance tracking
- Reduced errors and disputes
- Better access to justice

## Workflow Example

1. **Filing**: Claimant files case with defendant information and claim amount
2. **Service**: Court coordinates service of process to defendant
3. **Scheduling**: Hearing is scheduled once service is completed
4. **Hearing**: Court hears case and records outcome
5. **Judgment**: Court enters judgment with payment terms
6. **Collection**: Payments are tracked until judgment is satisfied

## Case Status Lifecycle

- **Filed**: Case submitted but not yet served
- **Service Pending**: Awaiting service of process completion
- **Service Complete**: Defendant has been served
- **Hearing Scheduled**: Court date set
- **Hearing Complete**: Hearing has occurred
- **Judgment Entered**: Court decision recorded
- **Payment Pending**: Judgment awaiting payment
- **Partially Paid**: Some payments received
- **Satisfied**: Judgment fully paid
- **Closed**: Case completed or dismissed

## Future Enhancements

- Electronic filing portal integration
- Automated hearing reminders via SMS/email
- Online payment processing
- Document attachment support
- Multi-jurisdiction support
- Mediation coordination features
- Appeal tracking capabilities
- Integration with collection agencies

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions:

- Create an issue in the GitHub repository
- Contact the development team
- Review documentation and examples

## Acknowledgments

Built with Clarity and Clarinet on the Stacks blockchain, this project demonstrates how blockchain technology can improve access to justice and streamline legal processes for small claims disputes.

---

**Note**: This system is designed for small claims court management and should be implemented with appropriate legal compliance measures, data protection protocols, and integration with existing court systems where applicable.
