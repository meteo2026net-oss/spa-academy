package com.example

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
// Keep the host-side test on a stable Robolectric SDK while the app compiles against API 36.
@Config(sdk = [35])
class ExampleRobolectricTest {

  @Test
  fun appName_matchesSpaAcademyBrand() {
    val context = ApplicationProvider.getApplicationContext<Context>()
    val appName = context.getString(R.string.app_name)
    assertEquals("SPA Academy", appName)
  }
}
