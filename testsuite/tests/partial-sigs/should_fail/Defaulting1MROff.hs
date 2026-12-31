{-# LANGUAGE PartialTypeSignatures #-}
module Defaulting1MROff where

-- Even without the MR, this signature forces monomorphism,
-- because of the partial signature with no '=>'
import Prelude

alpha :: _
alpha = 3
