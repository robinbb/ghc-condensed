{-# LANGUAGE TemplateHaskell #-}
module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

type T = Int

a = $(3 :: T)
