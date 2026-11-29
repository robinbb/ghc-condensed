{-# LANGUAGE TypeFamilies #-}
module T15149C where
import Text.Show (Show)
import Prelude (Double)
import T15149A
data instance An Double = AnDouble {an :: Double} deriving Show
