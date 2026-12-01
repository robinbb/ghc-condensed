{-# LANGUAGE TemplateHaskell, TypeAbstractions #-}

module Te where


$(
  [d|
    f :: forall a. a -> a
    f @t x = x :: t
  |]
  )
