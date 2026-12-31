{-# LANGUAGE TemplateHaskell #-}

module T25164 where

import Prelude

import T25164_aux ( genDoBlock )

$( genDoBlock )
