{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeOperators #-}
module T17461 where

import Data.Either (Either)

import Data.Kind

$([d| type (:+:) :: Type -> Type -> Type
      type (:+:) = Either
    |])
