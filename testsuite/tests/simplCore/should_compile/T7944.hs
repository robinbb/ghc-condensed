module T7944 where

import Data.Function (($))

import GHC.Exts
import Prelude (error)

-- Force specialisation of "go"

-- This is more or less just an ordinary fold
go :: SPEC -> [a] -> IntMap a -> IntMap a
go SPEC [] m = m
go SPEC (_:xs) m
 = go SPEC xs
 -- This would be the "worker function" of the fold
 $ Unary m
go _ _ _ = error "go: unexpected arguments"


-- Both constructors are necessary, despite only one being used
data IntMap a = Nil | Unary (IntMap a)
