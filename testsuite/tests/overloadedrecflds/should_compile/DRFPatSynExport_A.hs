{-# LANGUAGE PatternSynonyms #-}
module DRFPatSynExport_A where
import Data.Int (Int)
data S = MkS { m :: Int }
pattern MkT { m } = m
