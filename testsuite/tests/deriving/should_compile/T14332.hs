{-# LANGUAGE DeriveAnyClass #-}
module T14332 where

import Text.Show (Show)

import Data.Kind

class C a b

data D a = D
  deriving ( forall a'. C a'
           , Show :: Type -> Constraint
           )
