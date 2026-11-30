module Data.Monoid.Compat (
  module Base
, (<>)
) where

import Data.Semigroup (Semigroup((<>)))

import Data.Monoid as Base hiding ((<>))
import Data.Semigroup ((<>))
