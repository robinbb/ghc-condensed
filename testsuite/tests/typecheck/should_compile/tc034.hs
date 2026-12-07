module ShouldSucceed where

import Prelude (fromInteger)
import Prelude (error)

import Data.Bool (Bool(True))
import Data.Int (Int)

data AList a = ANull | ANode a (AList a)

type IntList = AList Int

g (ANull) = 2
g (ANode b (ANode c d)) | b = 3
                        | True = 4
g _ = error "g: unexpected argument"


