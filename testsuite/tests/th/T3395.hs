{-# LANGUAGE TemplateHaskell #-}
module T3395 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

foo = $(return $
     CompE
         [NoBindS (VarE $ mkName "undefined")
         ,BindS (VarP $ mkName "r1") (VarE $ mkName "undefined") ])
