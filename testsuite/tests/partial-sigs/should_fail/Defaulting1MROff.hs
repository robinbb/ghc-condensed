{-# LANGUAGE PartialTypeSignatures #-}
module Defaulting1MROff where

-- Even without the MR, this signature forces monomorphism,
-- because of the partial signature with no '=>'
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

alpha :: _
alpha = 3
