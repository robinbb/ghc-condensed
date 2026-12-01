{-# LANGUAGE DerivingStrategies, StandaloneDeriving, GeneralizedNewtypeDeriving,
             DerivingVia #-}

module T17328 where

import Data.Eq (Eq)

import T17328a ( N1, N2(..) )

deriving newtype instance Eq N1

