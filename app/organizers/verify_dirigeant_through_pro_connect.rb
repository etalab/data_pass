class VerifyDirigeantThroughProConnect < ApplicationOrganizer
  organize CheckProConnectDirigeantIdentity,
    CheckProConnectDirigeantSiret,
    CheckProConnectDirigeantACR,
    AssignProConnectDirigeantVerification,
    RecordProConnectDirigeantCertification
end
