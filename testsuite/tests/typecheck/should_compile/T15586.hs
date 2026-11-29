{-# LANGUAGE GADTs #-}

module STree where

import Prelude (undefined)

data STree a where
    STreeIM :: {
        l :: v a ,
        stree :: a
    } -> STree a

insert :: STree a -> STree a
insert s = s { stree = undefined }
