{-# LANGUAGE PartialTypeSignatures #-}
{-# LANGUAGE AllowAmbiguousTypes #-}

module T12382 where

import Data.Bool (Bool)
import Data.Proxy (Proxy)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Data.Monoid (Monoid(mempty))

import Data.Kind (Type)

minimal1_noksig :: forall m. ( _ ) => Proxy m -> Int -> Bool
minimal1_noksig _ _ = (mempty :: m) == (mempty :: m)

minimal1 :: forall (m :: Type). _ => Proxy m -> Bool
minimal1 _ = (mempty :: m) == (mempty :: m)

minimal2 :: forall m. (Eq m, _) => Bool
minimal2 = (mempty :: m) == (mempty :: m)

minimal3 :: forall m. (Monoid m, _) => Bool
minimal3 = (mempty :: m) == (mempty :: m)

minimal4 :: forall m. (Monoid m, Eq m) => Bool
minimal4 = (mempty :: m) == (mempty :: m)

