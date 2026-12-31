
module C where

import Prelude

import A
import {-# SOURCE #-} B

mkTyConApp :: Fingerprint -> Fingerprint
mkTyConApp f = fingerprintFingerprints [f]
