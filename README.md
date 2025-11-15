# Commercial Kitchen Fire Extinguisher Inspection

A blockchain-based fire safety platform scheduling monthly inspections, coordinating annual servicing, and maintaining extinguisher compliance for commercial kitchen operations.

## Overview

This smart contract system provides a decentralized solution for managing fire extinguisher inspections and maintenance in commercial kitchen environments. By leveraging blockchain technology, facility managers can maintain transparent, auditable records of all safety inspections and ensure continuous compliance with fire codes.

## Problem Statement

Commercial kitchens face significant fire hazards and must maintain strict fire safety compliance. Traditional paper-based inspection systems often result in missed inspections, lost documentation, and compliance violations. This system addresses these challenges by providing:

- **Automated Scheduling**: Never miss monthly or annual inspections
- **Immutable Records**: Permanent documentation of all inspections and servicing
- **Compliance Tracking**: Real-time monitoring of inspection status and due dates
- **Audit Trail**: Complete history of all fire safety activities
- **Accountability**: Clear assignment of inspection responsibilities

## Features

### Core Functionality

1. **Extinguisher Registration**
   - Register all fire extinguishers with unique identifiers
   - Document location, type, and capacity
   - Track installation and last service dates

2. **Monthly Inspection Management**
   - Schedule and conduct monthly visual inspections
   - Document inspection findings
   - Track inspector assignments
   - Flag issues requiring attention

3. **Annual Service Coordination**
   - Schedule comprehensive annual servicing
   - Document service activities and repairs
   - Track service provider information
   - Maintain service records

4. **Compliance Monitoring**
   - Real-time compliance status for each extinguisher
   - Automated alerts for overdue inspections
   - Regulatory compliance reporting
   - Non-compliance documentation

5. **Maintenance Tracking**
   - Document repairs and replacements
   - Track maintenance history
   - Monitor extinguisher condition
   - Schedule preventive maintenance

## Smart Contract Architecture

The system consists of one primary contract:

### extinguisher-inspection-coordinator

Manages all aspects of fire extinguisher inspection including monthly checks, annual servicing, compliance tracking, and maintenance documentation.

## Use Cases

### For Kitchen Managers
- Schedule and track monthly inspections
- Monitor compliance status across all extinguishers
- Document inspection findings
- Ensure regulatory compliance

### For Safety Officers
- Conduct systematic inspections
- Document deficiencies
- Track corrective actions
- Generate compliance reports

### For Service Providers
- Access service history
- Document service activities
- Schedule annual maintenance
- Track warranty information

### For Regulatory Auditors
- Review inspection records
- Verify compliance status
- Access complete audit trail
- Generate compliance reports

## Technical Requirements

- **Blockchain Platform**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Node Version**: 18.x or higher

## Getting Started

### Installation

```bash
# Clone the repository
git clone https://github.com/ajayisofia76/Commercial-kitchen-fire-extinguisher-inspection.git

# Navigate to project directory
cd Commercial-kitchen-fire-extinguisher-inspection

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start development console
clarinet console
```

## Contract Functions

### Public Functions

- `register-extinguisher`: Add new fire extinguisher to system
- `conduct-monthly-inspection`: Document monthly visual inspection
- `schedule-annual-service`: Arrange comprehensive annual servicing
- `complete-annual-service`: Record annual service completion
- `report-deficiency`: Document equipment issues
- `update-extinguisher-status`: Modify extinguisher operational status

### Read-only Functions

- `get-extinguisher-details`: Retrieve extinguisher information
- `get-inspection-history`: Access inspection records
- `get-compliance-status`: Check inspection compliance
- `get-service-history`: Review service records
- `get-overdue-inspections`: List overdue items

## Data Structures

### Extinguisher Record
- Unique identifier
- Location details
- Extinguisher type and capacity
- Installation date
- Last inspection date
- Last service date
- Current status

### Monthly Inspection Record
- Extinguisher ID
- Inspection date
- Inspector information
- Inspection findings
- Issues identified
- Follow-up required

### Annual Service Record
- Extinguisher ID
- Service date
- Service provider
- Work performed
- Parts replaced
- Next service due date

### Compliance Status
- Inspection status
- Days until next inspection
- Days until next service
- Compliance alerts
- Required actions

## Fire Safety Compliance

This system supports compliance with:

- NFPA 10: Standard for Portable Fire Extinguishers
- Local fire codes and ordinances
- OSHA workplace safety requirements
- Insurance company requirements
- Health department regulations

## Benefits

- **Improved Compliance**: Never miss required inspections
- **Reduced Liability**: Documented proof of fire safety compliance
- **Cost Efficiency**: Prevent equipment failures through proper maintenance
- **Enhanced Safety**: Ensure all extinguishers are operational
- **Simplified Audits**: Easy access to complete inspection records

## Inspection Checklist

Monthly inspections verify:
- Extinguisher is in designated location
- Access is not obstructed
- Operating instructions are legible
- Safety seals are intact
- Pressure gauge shows proper charge
- Physical damage is not present
- Inspection tag is current

Annual service includes:
- Complete internal examination
- Pressure testing as required
- Recharging if needed
- Replacement of worn parts
- Updated service documentation

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or support, please open an issue on GitHub or contact the development team.

## Acknowledgments

Developed to improve fire safety compliance in commercial kitchen operations through blockchain technology.
