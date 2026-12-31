module T9264 where

import Prelude

class C (a :: k) where
   type F (a :: k)
   type F (_ :: _) = Int
