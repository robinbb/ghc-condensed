
module C where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import A
import {-# SOURCE #-} B

mkTyConApp :: Fingerprint -> Fingerprint
mkTyConApp f = fingerprintFingerprints [f]
