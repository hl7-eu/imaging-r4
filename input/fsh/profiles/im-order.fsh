Profile: ServiceRequestOrderEuImaging
Parent: $EuServiceRequest
Title: "ServiceRequest: Imaging Order"
Description: """
An imaging order for a requested imaging procedure.
"""

* insert SetFmmAndStatusRule( 1, draft )

* category 1..*
  * insert SliceElement( #value, $this )
* category contains imaging 1..1
* category[imaging] = $sct#363679005 // "Imaging"

* identifier
  * insert SliceElement( #profile, $this )
* identifier contains accessionNumber 0..*
* identifier[accessionNumber] only AccessionNumberIdentifierEuImaging
// Enforce accession conformance even when an identifier fails profile-based slice matching.
* obeys eu-imaging-order-accession

* code
  * ^short = "Requested procedure"
* code from ProcedureEuImagingType (example)

* supportingInfo.extension contains 
    http://hl7.org/fhir/5.0/StructureDefinition/extension-ServiceRequest.supportingInfo named codeableConcept 0..*
// * supportingInfo.extension[codeableConcept]
//   * valueCodeableConcept from http://hl7.org/fhir/uv/ips/ValueSet/pregnancy-status-uv-ips

//R5* supportingInfo 0..*
//R5  * insert SliceElement( #value, $this )
//R5* supportingInfo contains pregnancy 0..1
//R5* supportingInfo[pregnancy] from http://hl7.org/fhir/uv/ips/ValueSet/pregnancy-status-uv-ips

// https://jira.hl7.org/browse/FHIR-59601 addresses the error mentioned by the publisher related to minimum number of extensions
* extension contains http://hl7.org/fhir/5.0/StructureDefinition/extension-ServiceRequest.reason named reason 0..*

// * status 1..1

// * subject 1..1
// * subject only Reference($EuPatient)

// // TODO obligation for client?
// * intent 1..1

// * insurance 0..1
//   * insert SetPopulateIfKnown
// * insurance only Reference(ImCoverage)

// * requester 0..1
//   * insert SetPopulateIfKnown
// * requester only Reference(ServiceRequestOrderEuImagingPlacer or $EuPatient)

// * authoredOn 0..1
//   * insert SetPopulateIfKnown

// * reason 0..*
//   * insert SetPopulateIfKnown
//   * ^short = "Clinical question/reason for the order"
//   * ^definition = "The reason for the order. Can be coded, textual or a reference to a structured element."



Invariant: eu-imaging-order-accession
Description: "Every identifier coded as ACSN SHALL conform to the Accession Number Identifier profile."
Severity: #error
Expression: "identifier.where(type.coding.where(system = 'http://terminology.hl7.org/CodeSystem/v2-0203' and code = 'ACSN').exists()).all(conformsTo('http://hl7.eu/fhir/imaging/StructureDefinition/AccessionNumberIdentifierEuImaging'))"

Mapping: DicomToServiceRequestOrderEuImaging
Source: ServiceRequestOrderEuImaging
Target: "http://nema.org/dicom"
Title: "Mapping from DICOM to Imaging Order"
Description: "Mapping from DICOM to Imaging Order."
* identifier[accessionNumber] -> "AccessionNumber (0008,0050)"
* subject -> "(0010/*)"
* note -> "RequestedProcedureDescription (0040,0100)"
* code -> "RequestedProcedureCodeSequence (0040,1001)"
* extension[reason].valueCodeableConcept.text -> "ReasonForTheRequestedProcedure (0040,1002)"
//R5* reason.concept.text -> "ReasonForTheRequestedProcedure (0040,1002)"
* extension[reason].valueCodeableConcept -> "ReasonForTheRequestedProcedure (0040,100A)"
//R5* reason.concept -> "ReasonForTheRequestedProcedure (0040,100A)"
