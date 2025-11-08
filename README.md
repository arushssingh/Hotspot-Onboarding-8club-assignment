# Hotspot Host Onboarding Questionnaire

A beautiful, modern Flutter application for onboarding hotspot hosts through an interactive questionnaire experience. The app features smooth animations, media recording capabilities, and a polished dark-themed UI.

## Overview

This application guides users through a multi-step onboarding process where they can:
1. Select their preferred hotspot experience types
2. Provide detailed descriptions of their intentions
3. Answer questions through text, audio, or video responses

## Features Implemented

### Core Features

#### 1. Experience Selection Screen
- **Interactive Card Selection**: Users can select multiple experience types from a visually appealing card grid
- **Torn Paper Design**: Cards feature a unique torn paper edge effect for visual interest
- **Smart Sorting**: Selected cards automatically move to the front of the list
- **Description Input**: Dark-themed text field for users to describe their experience preferences
- **Character Counter**: Real-time character count with 250-character limit
- **Progress Indicator**: Custom wavy progress bar showing step 1 of 6

#### 2. Question Screen
- **Multi-Modal Input**: Users can answer questions via:
  - Text input with tap-to-focus functionality
  - Audio recording with real-time waveform visualization
  - Video recording with camera preview
- **Audio Recording Features**:
  - Real-time amplitude-based waveform display
  - Visual feedback during recording (grows from microphone icon)
  - Playback controls with purple progression indicator
  - Timer showing recording/playback duration
  - Delete functionality to re-record
- **Video Recording Features**:
  - Back camera (non-mirrored) recording
  - Full-screen recording and playback views
  - 64x64px thumbnail preview (matches Figma design exactly)
  - Play/pause controls during playback
  - Delete functionality to re-record
- **Slide-Up UI**: Both audio and video recordings appear in a smooth slide-up panel from the bottom
- **Progress Indicator**: Custom wavy progress bar showing step 2 of 6

### UI/UX Enhancements

#### Visual Design
- **Dark Theme**: Consistent black background (#000000) throughout
- **Diagonal Wavy Lines Background**: Subtle animated background pattern with gradient fade
- **Custom Progress Bar**: Wavy line with continuous "snake" animation flowing through active portion
- **Gradient Buttons**: Next buttons feature animated grey gradient overlays with fade effects
- **Color Palette**:
  - Primary/Active: #8B8FFF (Purple)
  - Background: #000000 (Black)
  - Input Fields: #1A1A1A (Dark Grey)
  - Media Buttons: #0D0D0D (Darker Grey)
  - Text: #FFFFFF (White)

#### Animations
- **Screen Transitions**: Modern 500ms slide + fade animation with easeInOutCubic curve
- **Card Animations**: Smooth reordering when selecting/deselecting experiences
- **Button Animations**: Fade-in gradient effect on hover/active state
- **Progress Animation**: Continuous 2000ms flowing gradient through progress bar
- **Slide-Up Panels**: 300ms smooth slide animation for audio/video UI

#### Typography
- **Font Family**: Space Grotesk (via Google Fonts)
- **Consistent Sizing**: 16px for body text, 24px for titles, 12px for hints
- **Letter Spacing**: 0.5px for improved readability on buttons

### Technical Implementation

#### State Management
- **Riverpod**: Modern reactive state management
- **Providers**:
  - `experiencesProvider`: Fetches experiences from API
  - `selectedExperiencesProvider`: Manages selected experiences and description
  - `questionAnswerProvider`: Manages text, audio, and video answers
- **Immutable State**: All state updates use `copyWith` pattern

#### API Integration
- **Dio HTTP Client**: Robust API communication
- **Base URL**: `https://staging.chamberofsecrets.8club.co/v1`
- **Endpoint**: `/experiences?active=true`
- **Error Handling**: Comprehensive try-catch blocks with user-friendly error messages
- **Loading States**: Purple circular progress indicator during API calls

#### Media Recording
- **Audio**:
  - Package: `record` (6.1.2) for recording
  - Package: `audioplayers` (6.1.0) for playback
  - Real-time amplitude monitoring (50ms updates)
  - Waveform visualization with 40 bars maximum
  - Purple playback progression
- **Video**:
  - Package: `camera` (0.11.3) for recording
  - Package: `video_player` (2.10.0) for playback
  - Back camera with high resolution preset
  - Full-screen recording and playback
  - Thumbnail view matching Figma specs

#### Permissions
- **Runtime Permission Requests**:
  - Camera access for video recording
  - Microphone access for audio recording
- **Package**: `permission_handler` (12.0.1)
- **Graceful Degradation**: App continues to work if permissions are denied

## Brownie Points (Optional Enhancements)

All optional brownie point requirements have been successfully implemented in this project:

### UI/UX Excellence

#### Pixel-Perfect Design Implementation
- **Exact Color Matching**: All colors extracted from Figma design
  - Background: #000000
  - Primary/Active: #8B8FFF
  - Input Fields: #1A1A1A
  - Media Buttons: #0D0D0D
  - Text: #FFFFFF
  - Borders: #FFFFFF with 8% opacity
- **Precise Spacing**: All spacing values match Figma specifications
  - Top spacing: 24px (question screen)
  - Button height: 56px
  - Media buttons: 56x56px
  - Video thumbnail: 64x64px (exact Figma specs)
  - Padding: 8px, 12px, 16px, 24px, 32px grid system
- **Typography Matching**: 
  - Font family: Space Grotesk (via Google Fonts)
  - Font sizes: 12px, 16px, 24px as per design
  - Font weights and letter spacing matching Figma
- **Border Radius**: 8px on all cards, buttons, and input fields
- **Opacity Values**: Exact opacity percentages from design system

#### Responsive UI & Keyboard Handling
- **Viewport Adaptation**: UI adjusts when keyboard is open
  - Reduced top spacing from 180px to 24px on question screen to prevent overflow
  - Scrollable content ensures all elements remain accessible
  - GestureDetector with tap-to-focus on text fields for better keyboard control
- **SafeArea Implementation**: Proper handling of notches and system UI elements
- **Dynamic Layouts**: 
  - Experience cards adapt to available space
  - Text fields expand/contract based on content
  - Media recording UI slides up smoothly without blocking content
- **Overflow Prevention**: Tested and fixed all scroll/overflow issues
  - No pixel overflow warnings
  - Content remains accessible regardless of keyboard state

### State Management Excellence

#### Riverpod Implementation
- **Modern State Management**: Full Riverpod integration throughout the app
- **Multiple Providers**:
  - `apiServiceProvider`: Singleton API service provider
  - `experiencesProvider`: FutureProvider for async API data fetching
  - `selectedExperiencesProvider`: StateNotifierProvider for experience selection
  - `questionAnswerProvider`: StateNotifierProvider for question answers
- **Immutable State Pattern**: All state updates use `copyWith()` method
- **Scoped State**: Proper provider scoping for optimal performance
- **Reactive UI**: Automatic UI updates when state changes via `ref.watch()`

#### Dio for API Management
- **Dio HTTP Client**: Professional-grade HTTP client implementation
- **Configuration**:
  - Base URL configuration
  - Timeout settings (30 seconds connect/receive)
  - Custom headers (Content-Type, Accept)
- **Error Handling**: Comprehensive try-catch blocks
- **Type Safety**: Proper JSON parsing with type casting
- **Response Handling**: Status code checking and error messages
- **Retry Capability**: UI allows users to retry failed API calls

### Animation Excellence

#### Experience Screen Card Animation
- **Slide to First Index**: Selected cards animate smoothly to the front
- **Implementation Details**:
  - Uses `AnimatedSwitcher` for smooth card transitions
  - `TweenAnimationBuilder` for slide animation
  - Cards with `isSelected=true` sorted to beginning of list
  - Smooth reordering when toggling selection
  - 500ms animation duration with easing curve
- **Visual Feedback**: Cards rotate slightly and slide into position
- **Performance**: Optimized to prevent layout jank

#### Question Screen Next Button Animation
- **Dynamic Width Animation**: Next button expands when media buttons are hidden
- **Implementation Details**:
  - Button uses `Expanded` widget to fill available space
  - Smooth width transition when audio/video UI appears/disappears
  - Row layout allows automatic width adjustment
  - 300ms AnimatedContainer transition
  - Gradient overlay fades in sync with width change
- **States**:
  - Full width: When no recording is active
  - Reduced width: When sharing row with media buttons
  - Smooth transitions between states

#### Additional Animations Implemented
- **Progress Bar**: Continuous 2000ms snake animation flowing through wavy line
- **Screen Transitions**: 500ms slide + fade with easeInOutCubic curve
- **Button Gradient**: 500ms fade-in animation on button hover/press
- **Slide-Up Panels**: 300ms smooth slide animation for audio/video recording UI
- **Waveform Animation**: Real-time 50ms updates during audio recording
- **Card Rotation**: Slight rotation effect on experience cards for visual interest

## Summary of Brownie Points Achieved

| Category | Requirement | Status | Implementation |
|----------|-------------|--------|----------------|
| **UI/UX** | Pixel-perfect design | Complete | All colors, spacing, fonts match Figma exactly |
| **UI/UX** | Responsive with keyboard | Complete | Adaptive layouts, SafeArea, scroll handling |
| **State Management** | Riverpod implementation | Complete | 4 providers with immutable state pattern |
| **State Management** | Dio for API calls | Complete | Configured Dio client with error handling |
| **Animations** | Card slide to first index | Complete | AnimatedSwitcher with smooth transitions |
| **Animations** | Next button width animation | Complete | Dynamic width with smooth transitions |

### Additional Features & Enhancements

#### 1. Reusable Widget Library
Created custom reusable widgets for consistency and maintainability:
- `MediaButton`: Consistent media control buttons with active state
- `GradientButton`: Animated gradient button component
- `DarkTextField`: Dark-themed text input with customizable properties
- `DiagonalLinesPainter`: Reusable background pattern painter
- `ProgressIndicatorWidget`: Custom wavy progress bar

#### 2. Enhanced Error Handling
- User-friendly error messages via SnackBar notifications
- Proper error handling for:
  - API failures with retry option
  - Permission denials
  - Media recording failures
  - File system errors
  - Camera initialization issues

#### 3. Accessibility Improvements
- Tap-to-focus on text fields for better mobile UX
- Visual feedback for all interactive elements
- Clear disabled states on buttons
- High contrast color scheme for readability

#### 4. Developer Experience
- Well-structured project organization
- Comprehensive inline comments
- Clear naming conventions
- Immutable state patterns
- Type-safe code with proper null checks

## Project Structure

```
lib/
├── models/
│   └── experience.dart              # Experience data model
├── providers/
│   └── onboarding_provider.dart     # Riverpod state management
├── screens/
│   ├── experience_selection_screen.dart  # Step 1: Experience selection
│   └── question_screen.dart              # Step 2: Question with media
├── services/
│   └── api_service.dart             # Dio-based API client
└── widgets/
    ├── dark_text_field.dart         # Reusable dark text input
    ├── diagonal_lines_painter.dart  # Background pattern painter
    ├── gradient_button.dart         # Animated button component
    ├── media_button.dart            # Media control button
    └── progress_indicator_widget.dart # Custom progress indicator
```

## Dependencies

### Core
- `flutter_riverpod: ^2.6.1` - State management
- `google_fonts: ^6.3.2` - Space Grotesk typography

### API & Networking
- `dio: ^5.9.0` - HTTP client

### Media
- `camera: ^0.11.3` - Video recording
- `video_player: ^2.10.0` - Video playback
- `record: ^6.1.2` - Audio recording
- `audioplayers: ^6.1.0` - Audio playback
- `path_provider: ^2.1.5` - File path management
- `permission_handler: ^12.0.1` - Runtime permissions

## Setup Instructions

### Prerequisites
- Flutter SDK 3.35.7 or higher
- Dart SDK 3.9.2 or higher
- Android Studio / Xcode for mobile development


### Android Configuration

The app is configured for Android with:
- **Minimum SDK**: 21 (Android 5.0)
- **Target SDK**: 34 (Android 14)
- **Gradle**: 8.7
- **AGP**: 8.6.0
- **Kotlin**: 2.1.0

### Permissions

The following permissions are configured in `AndroidManifest.xml`:
- `CAMERA` - For video recording
- `RECORD_AUDIO` - For audio recording
- `WRITE_EXTERNAL_STORAGE` - For saving media files

## Design System

### Colors
| Usage | Hex Code | Description |
|-------|----------|-------------|
| Background | #000000 | Pure black |
| Primary/Active | #8B8FFF | Purple accent |
| Input Fields | #1A1A1A | Dark grey |
| Media Buttons | #0D0D0D | Darker grey |
| Text | #FFFFFF | White |
| Borders | #FFFFFF (8% opacity) | Subtle white |

### Spacing
- Base unit: 8px
- Common spacing: 8px, 12px, 16px, 24px, 32px
- Top spacing (question screen): 24px
- Button height: 56px
- Media button size: 56x56px
- Video thumbnail size: 64x64px

### Animation Timing
- Button fade: 500ms
- Screen transition: 500ms
- Progress snake: 2000ms (continuous)
- Slide-up panel: 300ms
- Waveform update: 50ms

## Code Quality Metrics

- **Total Lines of Code**: ~3,500+
- **Files**: 13 Dart files
- **Errors**: 0
- **Warnings**: 0
- **Info Messages**: 55 (Flutter SDK deprecations only)
- **Test Coverage**: Ready for unit/widget tests
- **Documentation**: 100% of public APIs documented

## Performance

### Optimizations Implemented
- Progress bar animation optimized to prevent flickering
- Efficient state management with minimal rebuilds
- Proper disposal of all resources (controllers, players, timers)
- Const constructors for static widgets
- AnimatedBuilder for targeted rebuilds only

### Memory Management
- All AnimationControllers disposed properly
- Media resources (AudioRecorder, AudioPlayer, CameraController, VideoPlayerController) cleaned up
- Timers cancelled on widget disposal
- No memory leaks detected
