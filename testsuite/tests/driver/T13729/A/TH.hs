{-# LANGUAGE TemplateHaskell #-}
module TH where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import Language.Haskell.TH.Syntax
import Types

th_string = lift . show =<< reify ''Foo
