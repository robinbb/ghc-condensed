{-# LANGUAGE AllowAmbiguousTypes #-}
-- Type of x is ambiguous

module T2693 where

import Prelude

import Data.Kind (Type)

type family TFn a :: Type

-- Boiled down version
f :: Maybe ()
f = do
  let Just x = undefined :: Maybe (TFn a)
  let _n = fst x + fst x
  return ()

f2 :: Maybe ()
f2 = do
  let x :: TFn a
      x = undefined 
  let _n = fst x + snd x
  return ()

-- Close to the original report
data PVR a = PVR {pvrX :: Int} deriving (Eq)

g :: () -> Maybe (TFn a)
g _ = undefined

h :: Maybe ()
h = do pvs <- mapM g undefined
       let _n = (map pvrX pvs) `min` (map pvrX pvs)
       undefined
