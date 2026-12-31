{-# LANGUAGE TemplateHaskell #-}

module T5452 where

import Prelude

import Language.Haskell.TH hiding (Type)
import Data.Kind (Type)

class C (f :: Type -> Type)
class D (f :: Type -> Type)

instance C ((,) Int)

$(do { ClassI _ [inst_dec] <- reify ''C
     ; let (o, ctx, ty) = case inst_dec of { InstanceD o' cxt' (AppT _ ty') _ -> (o', cxt', ty'); _ -> error "unexpected: unexpected value" }
     ; return [InstanceD o ctx
                         (foldl AppT (ConT ''D) [ty]) 
                         []
              ] })

