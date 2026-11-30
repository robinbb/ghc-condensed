{-# LANGUAGE TemplateHaskell #-}

module DBusTests.TH where

import Control.Monad ((>>=))

import DBus.Generation
import DBusTests.Generation

generateClient defaultGenerationParams testIntrospectionInterface
generateSignalsFromInterface defaultGenerationParams testIntrospectionInterface
