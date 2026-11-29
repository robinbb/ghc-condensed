module RuleDefiningPlugin where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Plugins

{-# RULES "unsound" forall x. show x = "SHOWED" #-}

plugin :: Plugin
plugin = defaultPlugin
