{-# LANGUAGE TemplateHaskell #-}

module T10047B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

-- Passing datacon name to varE should fail.
x = $(varE 'Just)
