//
//  StartTimeInputView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import SwiftUI

struct StartTimeInputView: View {

    @Binding var start: Date

    var body: some View {
        DatePicker("Start", selection: $start)
    }
}
