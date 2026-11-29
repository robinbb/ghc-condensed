{-# LANGUAGE ImpredicativeTypes, NoTypeAbstractions #-}
{-# LANGUAGE TemplateHaskell #-}

module T17594b_th where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Language.Haskell.TH as TH

id10 :: a -> a
id10 @($(TH.varT (TH.mkName "t"))) x = x :: t
