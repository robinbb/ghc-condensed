{-# LANGUAGE TypeApplications #-}
module T11947 where

import Data.Int (Int)
import Prelude (RealFloat(floatDigits), undefined)

theFloatDigits :: forall a. RealFloat a => Int
-- The type is ambiguous, despite potential defaulting
theFloatDigits = floatDigits (undefined @_ @a)
