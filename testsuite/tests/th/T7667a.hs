{-# LANGUAGE TemplateHaskell #-}

module T7667a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

   -- to be correct, this should be ConE, not VarE!
false = $( return $ VarE (mkName "False") )