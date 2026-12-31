{-# LANGUAGE TypeApplications #-}
module T11947 where

import Prelude

theFloatDigits :: forall a. RealFloat a => Int
-- The type is ambiguous, despite potential defaulting
theFloatDigits = floatDigits (undefined @_ @a)
