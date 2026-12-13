{-# LANGUAGE TypeAbstractions #-}

module Bug where

import GHC.Exts

type Bad :: forall v . TYPE v
type Bad @v = (forall (a1 :: TYPE v). a1) :: TYPE v

-- Note v /= v1.
