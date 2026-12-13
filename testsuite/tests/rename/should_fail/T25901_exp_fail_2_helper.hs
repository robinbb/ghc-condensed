{-# LANGUAGE TypeFamilies, TypeData #-}

module T25901_exp_fail_2_helper
    ( type ..     -- exports C, D, T, K, K1
    ) where

import Prelude (fromInteger)

import Data.Int (Int)

class C a where
  data D a
  m :: a

instance C Int where
  data D Int = E { f, f2 :: Int }
  m = v

data T = D | D2

type data K = K1

-- m, E, f, f2, D and D2 stay unexported; v, used by the instance above, uses
-- them (an unused name is an error here).
v = f (E (g D) (g D2))
  where
    g D  = m
    g D2 = f2 (E 0 0)