{-# LANGUAGE StandaloneDeriving #-}

module T7704 where

import Data.Int (Int)


data A1 = A1
data A2 = A2

data B1 a = B1
data B2 a = B2

data C1 a = C1
data C2 a = C2

data D1 f = D1 (f (D1 f))
data D2 f = D2 (f (D2 f))

data E1 (a :: k) f = E1 (f Int)
data E2 (a :: k) f = E2 (f Int)
