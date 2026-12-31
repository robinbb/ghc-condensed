{-# LANGUAGE TemplateHaskell
             , TypeApplications  #-}

module T12045TH1 where
import Prelude
import Data.Kind

$([d| type F :: k -> Type
      type family F a where
                     F @Type Int = Bool
                     F @(Type->Type) Maybe = Char |])


$([d| data family D (a :: k) |])

$([d| data instance D @Type _ = DBool |])

$([d| data instance D @(Type -> Type) _ = DChar |])
