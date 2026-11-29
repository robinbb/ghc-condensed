{-# LANGUAGE TemplateHaskell #-}

module T10946 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

m :: a -> a
m x = $$([||_||])
