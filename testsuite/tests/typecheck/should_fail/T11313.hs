{-# LANGUAGE TypeApplications #-}

module T11313 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

x = fmap @Type

-- test error message output, which was quite silly before
