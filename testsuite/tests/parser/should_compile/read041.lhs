-- Tests trac #210.

module ShouldCompile where

\begin{code}
  import Prelude
  main = foo
\end{code}

> foo = putStrLn "Foo"

