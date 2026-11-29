{-# LANGUAGE TypeApplications, AllowAmbiguousTypes #-}
module T11947 where

import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Double, Float, RealFloat(floatDigits), undefined)

theFloatDigits :: forall a. RealFloat a => Int
-- The type is ambiguous
theFloatDigits = floatDigits (undefined @_ @a)

foo :: IO ()
foo = print (theFloatDigits @Double, theFloatDigits @Float)
-- But the applications are not
