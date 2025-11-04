# Disaster Relief Coordination

A transparent disaster relief distribution platform built on the Stacks blockchain using Clarity smart contracts.

## Overview

The Disaster Relief Coordination system provides a decentralized solution for managing disaster relief operations with full transparency and accountability. This platform enables efficient coordination between relief organizations, accurate tracking of affected areas and their needs, and transparent donation and resource allocation.

## Features

### Needs Registry
- **Disaster Area Tracking**: Register and monitor disaster-affected geographical areas
- **Real-Time Needs Assessment**: Maintain updated lists of resource requirements for each affected area
- **Organization Coordination**: Enable multiple relief organizations to coordinate their efforts
- **Situation Updates**: Provide real-time status updates on disaster situations and relief progress
- **Resource Allocation Tracking**: Monitor which resources have been allocated to which areas
- **Priority Management**: Assign priority levels to different needs and areas

## Smart Contracts

### needs-registry.clar
The core contract that manages all disaster relief coordination operations:
- Tracks disaster-affected areas with location and severity information
- Maintains comprehensive resource requirement lists
- Coordinates between multiple relief organizations
- Provides real-time situation updates and status tracking
- Manages resource allocation and distribution records
- Implements access control for authorized relief coordinators

## Use Cases

1. **Emergency Response Teams**: Quickly assess and register disaster-affected areas
2. **Relief Organizations**: Coordinate efforts and avoid duplication of resources
3. **Donors**: Track how their donations are being allocated and used
4. **Government Agencies**: Monitor overall disaster response and resource distribution
5. **Local Communities**: Report needs and receive targeted assistance

## Technical Architecture

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Data Storage**: On-chain data maps for transparency
- **Access Control**: Role-based permissions for coordinators and organizations

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd disaster-relief-coordination

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Functions

### Public Functions
- `register-disaster-area`: Register a new disaster-affected area
- `update-area-status`: Update the status of a disaster area
- `add-resource-need`: Add a resource requirement for an area
- `fulfill-resource-need`: Mark a resource need as fulfilled
- `register-relief-organization`: Register an organization for coordination
- `allocate-resources`: Record resource allocation to an area

### Read-Only Functions
- `get-disaster-area`: Retrieve information about a specific disaster area
- `get-resource-needs`: Get all resource needs for an area
- `get-organization-info`: Fetch details about a relief organization
- `get-area-priority`: Check the priority level of a disaster area

## Security

- Role-based access control ensures only authorized users can modify critical data
- All transactions are recorded on-chain for full transparency
- Immutable audit trail of all relief operations and resource allocations

## Benefits

- **Transparency**: All operations recorded on the blockchain
- **Coordination**: Prevents duplication and ensures efficient resource use
- **Accountability**: Clear tracking of who allocated what resources where
- **Speed**: Quick assessment and response to disaster situations
- **Trust**: Donors and stakeholders can verify resource allocation

## Contributing

Contributions are welcome! Please follow standard Git workflow:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

## Acknowledgments

Built with Clarity for the Stacks blockchain ecosystem, enabling transparent and efficient disaster relief coordination.
