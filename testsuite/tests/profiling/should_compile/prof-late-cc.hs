{-# LANGUAGE MagicHash #-}
module Test where

import GHC.Exts

-- This caused problems during implementation.
-- See #20938
foo x = tagToEnum# x :: Bool

bar x = ({-# SCC scc_bar #-} tagToEnum#) x :: Bool
