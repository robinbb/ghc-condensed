{-# LANGUAGE TemplateHaskell #-}

module T25164 where

import Control.Monad ((>>=))

import T25164_aux ( genDoBlock )

$( genDoBlock )
