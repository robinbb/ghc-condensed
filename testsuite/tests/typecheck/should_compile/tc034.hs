module ShouldSucceed where

import Prelude

data AList a = ANull | ANode a (AList a)

type IntList = AList Int

g (ANull) = 2
g (ANode b (ANode _ _)) | b = 3
                        | True = 4
g _ = error "g: unexpected argument"


