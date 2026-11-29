{-# LANGUAGE TemplateHaskell #-}

module T10047A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

-- Passing var name to conE should fail.
x = $(conE 'id)
