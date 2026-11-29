{-# LANGUAGE TemplateHaskell #-}

module T10945 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$$(return [
   SigD (mkName "m")
        (ForallT [PlainTV (mkName "a") SpecifiedSpec]
                 []
                 (AppT (AppT ArrowT (VarT (mkName "a"))) (VarT (mkName "a"))))
 , FunD (mkName "m")
        [Clause [VarP (mkName "x")] (NormalB (VarE (mkName "x"))) []]
 ])
