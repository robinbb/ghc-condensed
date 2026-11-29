{-# LANGUAGE TemplateHaskell #-}

module T13450TH where

import Prelude  -- prelude-imports: no dump; list the names by hand

example = foo
  where foo = ''
