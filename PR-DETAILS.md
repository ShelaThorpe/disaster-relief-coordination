## Overview

This PR introduces the disaster relief coordination platform with the needs-registry smart contract. The system enables transparent and efficient management of disaster relief operations on the Stacks blockchain.

## Changes

### Smart Contract: needs-registry.clar

A comprehensive Clarity smart contract (371 lines) that manages all aspects of disaster relief coordination:

**Core Features:**
- **Disaster Area Management**: Register and track disaster-affected areas with location, severity, and priority levels
- **Resource Needs Tracking**: Maintain detailed lists of resource requirements with urgency levels and fulfillment status
- **Relief Organization Coordination**: Register and manage relief organizations participating in disaster response
- **Resource Allocation**: Record and track resource allocations from organizations to specific needs
- **Access Control**: Role-based permissions for coordinators and contract owner

**Data Structures:**
- `disaster-areas`: Stores area information with status tracking (Active, Stabilized, Resolved)
- `resource-needs`: Tracks individual resource requirements with quantity and fulfillment data
- `relief-organizations`: Maintains organization profiles and activity status
- `resource-allocations`: Records all resource distribution activities
- `coordinators`: Manages authorized relief coordinators

**Public Functions:**
- `register-disaster-area`: Register new disaster-affected areas with priority levels
- `update-area-status`: Update disaster area status as situation changes
- `add-resource-need`: Add specific resource requirements for disaster areas
- `fulfill-resource-need`: Mark resource needs as fulfilled
- `register-relief-organization`: Register organizations for coordination
- `allocate-resources`: Record resource allocations with quantity tracking
- `add-coordinator` / `remove-coordinator`: Manage coordinator permissions
- `update-organization-status`: Activate or deactivate organizations

**Read-Only Functions:**
- Multiple getter functions for areas, needs, organizations, and allocations
- Statistics functions for total counts
- Coordinator verification function

**Constants:**
- Status levels: Active, Stabilized, Resolved
- Priority levels: Critical, High, Medium
- Comprehensive error codes for validation

## Benefits

- **Transparency**: All relief operations recorded immutably on-chain
- **Coordination**: Prevents resource duplication and ensures efficient allocation
- **Accountability**: Clear audit trail of who allocated what resources where
- **Real-time Updates**: Current situation status accessible to all stakeholders
- **Trust**: Donors and public can verify proper resource distribution

## Testing

Contract syntax validated with `clarinet check` - all checks passed successfully.

## Documentation

Comprehensive README.md included with:
- System overview and features
- Use cases for different stakeholders
- Technical architecture details
- Getting started guide
- Function documentation

## Technical Details

- **Language**: Clarity (Stacks blockchain)
- **Contract Size**: 371 lines
- **Data Maps**: 5 primary maps for structured data storage
- **Security**: Role-based access control for critical operations
