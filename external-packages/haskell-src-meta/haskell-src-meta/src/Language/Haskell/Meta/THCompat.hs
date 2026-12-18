{-# LANGUAGE CPP #-}
module Language.Haskell.Meta.THCompat (
    module Language.Haskell.Meta.THCompat
) where

import Language.Haskell.TH.Syntax


conP :: Name -> [Pat] -> Pat
conP name = ConP name []


plainTV :: Name -> TyVarBndr Specificity
plainTV n = PlainTV n SpecifiedSpec


type TyVarBndr_ flag = TyVarBndr flag
