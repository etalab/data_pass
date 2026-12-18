class VerifyDirigeantThroughProConnect < ApplicationOrganizer
  organize CheckProConnectDirigeantIdentity,
    CheckProConnectDirigeantSiret,
    CheckProConnectDirigeantACR,
    CheckProConnectDirigeantSession,
    AssignProConnectDirigeantVerification,
    RecordProConnectDirigeantCertification
end
