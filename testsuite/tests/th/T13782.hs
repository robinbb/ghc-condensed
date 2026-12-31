{-# LANGUAGE TemplateHaskell #-}
module T13782 where

import Prelude
import Data.Proxy (Proxy)

import Language.Haskell.TH

$(do TyConI (DataD _ _ [KindedTV a1 _ _] _ _ _) <- reify ''Maybe
     [f,a2] <- mapM newName ["f","a"]
     return [ SigD f (ForallT [PlainTV a1 SpecifiedSpec,
                               KindedTV a2 SpecifiedSpec (AppT (ConT ''Maybe) (VarT a1))]
                   [] (AppT (AppT ArrowT (AppT (ConT ''Proxy) (VarT a2))) (ConT ''Int)))
            , ValD (VarP f) (NormalB (LamE [WildP] (LitE (IntegerL 42)))) []
            ])
