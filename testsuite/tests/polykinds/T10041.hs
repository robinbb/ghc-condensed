{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeOperators, GADTs #-}

module T10041 where

data family Sing (a :: k)
data instance Sing (_ :: [_]) where
  SNil :: Sing '[]

class SingI (a :: ĸ) where